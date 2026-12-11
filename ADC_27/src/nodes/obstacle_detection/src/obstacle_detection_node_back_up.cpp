#include <rclcpp/rclcpp.hpp>
#include <sensor_msgs/msg/image.hpp>
#include <cv_bridge/cv_bridge.h>

#include <cmath>
#include <deque>
#include <functional>
#include <limits>
#include <memory>
#include <mutex>
#include <string>

#include <opencv2/core.hpp>
#include <opencv2/highgui.hpp>
#include <yaml-cpp/yaml.h>

// Custom message interface
#include "cam_msg_interface/msg/pixel3_d_array.hpp"
#include "cam_msg_interface/msg/pixel3_d.hpp"

#include "/ADC_27/src/nodes/cam_node/include/cam_node/detectObstacles.hpp"

class ObstacleDetectionNode : public rclcpp::Node
{
public:
    ObstacleDetectionNode()
        : Node("obstacle_detection_node")
    {

        this->set_parameter(rclcpp::Parameter("use_sim_time", true));

        // Configurable parameters - obstacle related topic for subscripon
        const std::string topic_name =
            this->declare_parameter<std::string>(
                "point_map_topic",
                "/pixel_3d");

        const std::string camera_topic =
            this->declare_parameter<std::string>(
                "camera_topic",
                "/vehicles/beamng_bridge/sensors/camera_L/colour");

        const std::string config_path =
            this->declare_parameter<std::string>(
                "camera_config_path",
                "/ADC_27/configData/cam_config/CameraConfig.yaml");

        max_time_diff_sec_ =
            this->declare_parameter<double>("max_time_diff_sec", 0.05); // 50 ms tolerance

        // Load camera dimensions once at startup instead of on every frame.
        YAML::Node cfg_node = YAML::LoadFile(config_path);
        image_width_ = cfg_node["image_width"].as<int>();
        image_height_ = cfg_node["image_height"].as<int>();

        // Two separate MutuallyExclusive callback groups:
        // Allows pointMapCallback and cameraCallback to run in parallel on separate threads,
        // while preventing either callback from overlapping with itself.
        point_map_cb_group_ = this->create_callback_group(
            rclcpp::CallbackGroupType::MutuallyExclusive);
        camera_cb_group_ = this->create_callback_group(
            rclcpp::CallbackGroupType::MutuallyExclusive);

        rclcpp::SubscriptionOptions point_map_options;
        point_map_options.callback_group = point_map_cb_group_;

        rclcpp::SubscriptionOptions camera_options;
        camera_options.callback_group = camera_cb_group_;

        // 1. Subscribe to the 3D-to-pixel mapping
        point_map_sub_ =
            this->create_subscription<cam_msg_interface::msg::Pixel3DArray>(
                topic_name,
                rclcpp::QoS(rclcpp::KeepLast(1)),
                std::bind(
                    &ObstacleDetectionNode::pointMapCallback,
                    this,
                    std::placeholders::_1),
                point_map_options);

        // 2. Subscribe to the camera image (Visual Debug)
        camera_sub_ =
            this->create_subscription<sensor_msgs::msg::Image>(
                camera_topic,
                rclcpp::QoS(rclcpp::KeepLast(5)),
                std::bind(
                    &ObstacleDetectionNode::cameraCallback,
                    this,
                    std::placeholders::_1),
                camera_options);

        // Optional mask publisher
        mask_pub_ = this->create_publisher<sensor_msgs::msg::Image>(
            "/obstacle_mask",
            rclcpp::QoS(rclcpp::KeepLast(1)));

        RCLCPP_INFO(
            this->get_logger(),
            "Obstacle detection node initialized (%dx%d).",
            image_width_,
            image_height_);

        RCLCPP_INFO(
            this->get_logger(),
            "Subscribed to: %s and %s (parallel execution enabled)",
            topic_name.c_str(),
            camera_topic.c_str());
    }

private:
    struct StampedMask
    {
        rclcpp::Time stamp;
        cv::Mat1b mask;
    };

    // ==================================================
    // HELPER: CONVERT PIXEL3DARRAY TO OPENCV MATRIX
    // ==================================================

    cv::Mat_<cv::Vec3d> convertPixelMapToOpenCV(
        const cam_msg_interface::msg::Pixel3DArray &msg) const
    {
        cv::Mat_<cv::Vec3d> uv2XYZ(
            image_height_,
            image_width_,
            cv::Vec3d(
                std::numeric_limits<double>::quiet_NaN(),
                std::numeric_limits<double>::quiet_NaN(),
                std::numeric_limits<double>::quiet_NaN()));

        for (const cam_msg_interface::msg::Pixel3D &p : msg.correspondences)
        {
            if (p.u < 0 || p.u >= image_width_ ||
                p.v < 0 || p.v >= image_height_)
            {
                continue;
            }

            if (!std::isfinite(p.x) ||
                !std::isfinite(p.y) ||
                !std::isfinite(p.z))
            {
                continue;
            }

            uv2XYZ(p.v, p.u) = cv::Vec3d(p.x, p.y, p.z);
        }

        return uv2XYZ;
    }

    // ==================================================
    // OBSTACLE SUBSCRIBER CALLBACK (THREAD A)
    // ==================================================

    void pointMapCallback(
        const cam_msg_interface::msg::Pixel3DArray::ConstSharedPtr msg)
    {
        cv::Mat_<cv::Vec3d> XYZ_cam = convertPixelMapToOpenCV(*msg);

        RCLCPP_INFO_THROTTLE(
            this->get_logger(),
            *this->get_clock(),
            2000,
            "Receiving 3D pixel mapping data.");

        if (detectRoad(road_plane_, XYZ_cam))
        {
            detectObstacles(
                XYZ_cam,
                road_plane_,
                obstacleTreshold_,
                heightMap_,
                obstacleMask_,
                upDirecton);

            // const rclcpp::Time publish_sim_time = this->get_clock()->now();
            const rclcpp::Time msg_stamp(msg->header.stamp);

            {
                // Protected by buffer_mutex_ while cameraCallback reads concurrently
                std::lock_guard<std::mutex> lock(buffer_mutex_);

                mask_buffer_.push_back(StampedMask{msg_stamp, obstacleMask_.clone()});

                while (mask_buffer_.size() > max_buffer_size_)
                {
                    mask_buffer_.pop_front();
                }
            }
        }
    }

    // ==================================================
    // CAMERA SUBSCRIBER CALLBACK (THREAD B)
    // ==================================================

    void cameraCallback(const sensor_msgs::msg::Image::ConstSharedPtr msg)
    {
        cv::Mat frame_bgr;
        try
        {
            frame_bgr = cv_bridge::toCvCopy(msg, "bgr8")->image;
        }
        catch (const cv_bridge::Exception &e)
        {
            RCLCPP_ERROR(this->get_logger(), "Camera cv_bridge error: %s", e.what());
            return;
        }

        const rclcpp::Time cam_stamp(msg->header.stamp);
        cv::Mat1b matched_mask;
        double best_diff = std::numeric_limits<double>::max();

        {
            // Protected by buffer_mutex_ while pointMapCallback writes concurrently
            std::lock_guard<std::mutex> lock(buffer_mutex_);

            auto best_it = mask_buffer_.end();
            for (auto it = mask_buffer_.begin(); it != mask_buffer_.end(); ++it)
            {
                const double diff = std::abs((cam_stamp - it->stamp).seconds());
                if (diff < best_diff)
                {
                    best_diff = diff;
                    best_it = it;
                }
            }

            if (best_it != mask_buffer_.end() && best_diff <= max_time_diff_sec_)
            {
                matched_mask = best_it->mask.clone();
                mask_buffer_.erase(mask_buffer_.begin(), std::next(best_it));
            }
        }

        if (matched_mask.empty())
        {
            RCLCPP_WARN_THROTTLE(
                this->get_logger(),
                *this->get_clock(),
                2000,
                "No obstacle mask matched camera timestamp %.3f (closest diff: %.3f s)",
                cam_stamp.seconds(),
                best_diff);
            return;
        }

        drawDetectedObstacles(matched_mask, frame_bgr);

        cv::imshow("Visual Debug - Detected Obstacles", frame_bgr);
        cv::waitKey(1);
    }

    // ==================================================
    // ROS 2 MEMBERS
    // ==================================================

    rclcpp::CallbackGroup::SharedPtr point_map_cb_group_;
    rclcpp::CallbackGroup::SharedPtr camera_cb_group_;

    rclcpp::Subscription<cam_msg_interface::msg::Pixel3DArray>::SharedPtr point_map_sub_;
    rclcpp::Subscription<sensor_msgs::msg::Image>::SharedPtr camera_sub_;
    rclcpp::Publisher<sensor_msgs::msg::Image>::SharedPtr mask_pub_;

    // ==================================================
    // BUFFER & SYNC MEMBERS
    // ==================================================

    std::mutex buffer_mutex_;
    std::deque<StampedMask> mask_buffer_;
    double max_time_diff_sec_ = 0.05;
    size_t max_buffer_size_ = 30;

    // ==================================================
    // CAMERA & OBSTACLE TERMS
    // ==================================================

    int image_width_ = 0;
    int image_height_ = 0;

    RoadPlane road_plane_;
    cv::Mat1d heightMap_;
    double obstacleTreshold_ = 0.25; // meters
    cv::Vec3d upDirecton = cv::Vec3d(0.0, -1.0, 0.0);
    cv::Mat1b obstacleMask_;
};

// ==================================================
// MAIN
// ==================================================

int main(int argc, char **argv)
{
    rclcpp::init(argc, argv);

    auto node = std::make_shared<ObstacleDetectionNode>();

    // MultiThreadedExecutor allows different callback groups to execute concurrently
    rclcpp::executors::MultiThreadedExecutor executor;
    executor.add_node(node);
    executor.spin();

    rclcpp::shutdown();

    return 0;
}