#include <memory>
#include <functional>
#include <vector>
#include <cmath>
#include <chrono>
#include <cstddef>
#include <string>

#include <rclcpp/rclcpp.hpp>

#include <sensor_msgs/msg/image.hpp>
#include <std_msgs/msg/header.hpp>
#include <cv_bridge/cv_bridge.h>

#include <opencv2/opencv.hpp>
#include <yaml-cpp/yaml.h>

#include <message_filters/subscriber.h>
#include <message_filters/synchronizer.h>
#include <message_filters/sync_policies/approximate_time.h>

#include "cam_msg_interface/msg/pixel3_d.hpp"
#include "cam_msg_interface/msg/pixel3_d_array.hpp"

// Existing camera-processing headers
#include "readConfig.hpp"
#include "pinholeBackProjection.hpp"

class CameraPublisher : public rclcpp::Node
{
public:
    CameraPublisher()
        : Node(
              "camera_publisher",
              rclcpp::NodeOptions().append_parameter_override(
                  "use_sim_time", true))
    {
        // =============================================
        // 0. Load shared stereo & obstacle configuration
        // =============================================

        const std::string shared_cfg_path =
            this->declare_parameter<std::string>(
                "shared_config_path",
                "/home/base/ADC_27/configData/cam_config/StereoObstacleConfig.yaml");

        const YAML::Node shared_cfg = YAML::LoadFile(shared_cfg_path);

        // =============================================
        // 1. Load camera calibration
        // =============================================

        const std::string cam_cfg_path =
            shared_cfg["paths"]["camera_config_path"].as<std::string>();

        camera_params_ = loadCameraParams(cam_cfg_path);

        // =============================================
        // 2. Initialize StereoSGBM
        // =============================================

        const YAML::Node sgbm_cfg = shared_cfg["stereo_sgbm"];

        const int minDisparity = sgbm_cfg["min_disparity"].as<int>();
        const int numDisparities = sgbm_cfg["num_disparities"].as<int>();
        const int blockSize = sgbm_cfg["block_size"].as<int>();
        const int disp12MaxDiff = sgbm_cfg["disp12_max_diff"].as<int>();
        const int preFilterCap = sgbm_cfg["pre_filter_cap"].as<int>();
        const int uniquenessRatio = sgbm_cfg["uniqueness_ratio"].as<int>();
        const int speckleWindowSize = sgbm_cfg["speckle_window_size"].as<int>();
        const int speckleRange = sgbm_cfg["speckle_range"].as<int>();
        const int stereoSyncMaxMs = sgbm_cfg["stereo_sync_max_ms"].as<int>();

        const int cn = 1;

        const int P1 = 8 * cn * blockSize * blockSize;
        const int P2 = 32 * cn * blockSize * blockSize;

        stereo_ = cv::StereoSGBM::create(
            minDisparity,
            numDisparities,
            blockSize,
            P1,
            P2,
            disp12MaxDiff,
            preFilterCap,
            uniquenessRatio,
            speckleWindowSize,
            speckleRange,
            cv::StereoSGBM::MODE_SGBM_3WAY);

        // =============================================
        // 3. Create Pixel3DArray and synchronized left image publishers
        // =============================================

        const YAML::Node topics_cfg = shared_cfg["topics"];

        publisher_ = this->create_publisher<
            cam_msg_interface::msg::Pixel3DArray>(
            topics_cfg["point_map_3d"].as<std::string>(),
            rclcpp::QoS(1));

        left_image_pub_ = this->create_publisher<
            sensor_msgs::msg::Image>(
            topics_cfg["synced_left_camera"].as<std::string>(),
            rclcpp::QoS(1));

        // =============================================
        // 4. Subscribe to left and right cameras
        // =============================================

        auto qos = rclcpp::QoS(rclcpp::KeepLast(1));

        sub_left_.subscribe(
            this,
            topics_cfg["raw_left_camera"].as<std::string>(),
            qos.get_rmw_qos_profile());

        sub_right_.subscribe(
            this,
            topics_cfg["raw_right_camera"].as<std::string>(),
            qos.get_rmw_qos_profile());

        // =============================================
        // 5. Synchronize stereo image streams
        // =============================================

        sync_ = std::make_shared<
            message_filters::Synchronizer<ApproxSyncPolicy>>(
            ApproxSyncPolicy(1),
            sub_left_,
            sub_right_);

        sync_->getPolicy()->setMaxIntervalDuration(
            rclcpp::Duration(std::chrono::milliseconds(stereoSyncMaxMs)));

        sync_->registerCallback(
            std::bind(
                &CameraPublisher::stereoCallback,
                this,
                std::placeholders::_1,
                std::placeholders::_2));

        RCLCPP_INFO(
            this->get_logger(),
            "CameraPublisher initialized");
    }

private:
    // =============================================
    // Approximate-time synchronization policy
    // =============================================

    using ApproxSyncPolicy =
        message_filters::sync_policies::ApproximateTime<
            sensor_msgs::msg::Image,
            sensor_msgs::msg::Image>;

    // =============================================
    // Stereo processing callback
    // =============================================

    void stereoCallback(
        const sensor_msgs::msg::Image::ConstSharedPtr msg_left,
        const sensor_msgs::msg::Image::ConstSharedPtr msg_right)
    {
        try
        {
            // 1. Convert ROS images to OpenCV

            cv::Mat left = cv_bridge::toCvCopy(
                               msg_left, "bgr8")
                               ->image;

            cv::Mat right = cv_bridge::toCvCopy(
                                msg_right, "bgr8")
                                ->image;

            // 2. Perform stereo reconstruction

            cv::Mat cloud_buffer;

            cv::Mat point_cloud_3D = pinHole2XYZ(
                left,
                right,
                stereo_,
                camera_params_,
                cloud_buffer);

            // 3. Validate reconstructed point cloud

            if (point_cloud_3D.empty() ||
                point_cloud_3D.type() != CV_32FC3)
            {
                RCLCPP_ERROR(
                    this->get_logger(),
                    "Invalid reconstructed XYZ point cloud");

                return;
            }

            // 4. Publish the synchronized left image and complete 3D mapping

            left_image_pub_->publish(*msg_left);

            publishData(
                point_cloud_3D,
                msg_left->header);
        }
        catch (const cv_bridge::Exception &e)
        {
            RCLCPP_ERROR(
                this->get_logger(),
                "cv_bridge exception: %s",
                e.what());
        }
    }

    // =============================================
    // Publish complete XYZ mapping
    // =============================================

    void publishData(
        const cv::Mat &xyzMat,
        const std_msgs::msg::Header &image_header)
    {
        cam_msg_interface::msg::Pixel3DArray msg;

        // Preserve original camera measurement timestamp
        msg.header = image_header;

        // Reserve space for the entire image
        msg.correspondences.reserve(
            static_cast<std::size_t>(xyzMat.rows) *
            static_cast<std::size_t>(xyzMat.cols));

        // Iterate through EVERY pixel in the XYZ matrix

        for (int v = 0; v < xyzMat.rows; ++v)
        {
            for (int u = 0; u < xyzMat.cols; ++u)
            {
                // Retrieve XYZ coordinates
                const cv::Vec3f xyz =
                    xyzMat.at<cv::Vec3f>(v, u);

                // Reject invalid measurements
                if (!std::isfinite(xyz[0]) ||
                    !std::isfinite(xyz[1]) ||
                    !std::isfinite(xyz[2]) ||
                    xyz[2] <= 0.0f)
                {
                    continue;
                }

                cam_msg_interface::msg::Pixel3D point;

                // Original image pixel coordinates
                point.u = u;
                point.v = v;

                // Reconstructed 3D coordinates
                point.x = xyz[0];
                point.y = xyz[1];
                point.z = xyz[2];

                msg.correspondences.push_back(point);
            }
        }

        // Publish the complete mapping

        publisher_->publish(msg);

        RCLCPP_INFO(
            this->get_logger(),
            "Published %zu / %d pixels (image: %d x %d)",
            msg.correspondences.size(),
            xyzMat.rows * xyzMat.cols,
            xyzMat.cols,
            xyzMat.rows);
    }

    // =============================================
    // Class members
    // =============================================

    message_filters::Subscriber<sensor_msgs::msg::Image> sub_left_;
    message_filters::Subscriber<sensor_msgs::msg::Image> sub_right_;

    std::shared_ptr<
        message_filters::Synchronizer<ApproxSyncPolicy>>
        sync_;

    cv::Ptr<cv::StereoSGBM> stereo_;

    CameraParams camera_params_;

    rclcpp::Publisher<
        cam_msg_interface::msg::Pixel3DArray>::SharedPtr publisher_;

    rclcpp::Publisher<
        sensor_msgs::msg::Image>::SharedPtr left_image_pub_;
};

int main(int argc, char *argv[])
{
    rclcpp::init(argc, argv);

    auto node = std::make_shared<CameraPublisher>();

    rclcpp::spin(node);

    rclcpp::shutdown();

    return 0;
}