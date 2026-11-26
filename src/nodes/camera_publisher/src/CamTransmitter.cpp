
#include <memory>
#include <functional>
#include <vector>
#include <cmath>
#include <chrono>
#include <cstddef>

#include <rclcpp/rclcpp.hpp>

#include <sensor_msgs/msg/image.hpp>
#include <std_msgs/msg/header.hpp>
#include <cv_bridge/cv_bridge.h>

#include <opencv2/opencv.hpp>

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
        // 1. Load camera calibration
        // =============================================

        camera_params_ = loadCameraParams(
            "/home/base/ADC_27/configData/cam_config/CameraConfig.yaml");

        // =============================================
        // 2. Initialize StereoSGBM
        // =============================================

        const int minDisparity = 0;
        const int numDisparities = 16 * 14;
        const int blockSize = 5;

        const int cn = 1;

        const int P1 = 8 * cn * blockSize * blockSize;
        const int P2 = 32 * cn * blockSize * blockSize;

        stereo_ = cv::StereoSGBM::create(
            minDisparity,
            numDisparities,
            blockSize,
            P1,
            P2,
            1,
            63,
            10,
            50,
            2,
            cv::StereoSGBM::MODE_SGBM_3WAY);

        // =============================================
        // 3. Create Pixel3DArray publisher
        // =============================================

        publisher_ = this->create_publisher<
            cam_msg_interface::msg::Pixel3DArray>(
            "/pixel_3d",
            rclcpp::QoS(1));

        // =============================================
        // 4. Subscribe to left and right cameras
        // =============================================

        auto qos = rclcpp::QoS(rclcpp::KeepLast(1));

        sub_left_.subscribe(
            this,
            "/vehicles/beamng_bridge/sensors/camera_L/colour",
            qos.get_rmw_qos_profile());

        sub_right_.subscribe(
            this,
            "/vehicles/beamng_bridge/sensors/camera_R/colour",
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
            rclcpp::Duration(std::chrono::milliseconds(20)));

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

            // 4. Publish the complete 3D mapping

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
};

int main(int argc, char *argv[])
{
    rclcpp::init(argc, argv);

    auto node = std::make_shared<CameraPublisher>();

    rclcpp::spin(node);

    rclcpp::shutdown();

    return 0;
}
