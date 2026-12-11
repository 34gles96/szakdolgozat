#include <rclcpp/rclcpp.hpp>
#include <sensor_msgs/msg/image.hpp>
#include <cv_bridge/cv_bridge.h>

#include <chrono>
#include <cmath>
#include <ctime>
#include <deque>
#include <functional>
#include <iomanip>
#include <limits>
#include <memory>
#include <mutex>
#include <sstream>
#include <string>
#include <utility>

#include <opencv2/core.hpp>
#include <opencv2/highgui.hpp>
#include <yaml-cpp/yaml.h>

// Custom message interface
#include "cam_msg_interface/msg/pixel3_d_array.hpp"
#include "cam_msg_interface/msg/pixel3_d.hpp"

#include "/ADC_27/src/nodes/cam_node/include/cam_node/detectObstacles.hpp"

#include "videoRecorder_Obstacle.hpp"

class ObstacleDetectionNode : public rclcpp::Node
{
public:
    ObstacleDetectionNode()
        : Node("obstacle_detection_node")
    {
        this->set_parameter(rclcpp::Parameter("use_sim_time", true));

        // Load shared stereo & obstacle configuration
        const std::string shared_cfg_path =
            this->declare_parameter<std::string>(
                "shared_config_path",
                "/ADC_27/configData/cam_config/StereoObstacleConfig.yaml");

        const YAML::Node shared_cfg = YAML::LoadFile(shared_cfg_path);

        // Configurable parameters - obstacle related topic for subscription
        const std::string topic_name =
            shared_cfg["topics"]["point_map_3d"].as<std::string>();

        const std::string camera_topic =
            shared_cfg["topics"]["synced_left_camera"].as<std::string>();

        const std::string mask_topic =
            shared_cfg["topics"]["obstacle_mask"].as<std::string>();

        const std::string config_path =
            shared_cfg["paths"]["camera_config_path"].as<std::string>();

        max_time_diff_sec_ =
            shared_cfg["obstacle_detection"]["max_time_diff_sec"].as<double>(); // tolerance from shared YAML

        obstacleTreshold_ =
            shared_cfg["obstacle_detection"]["obstacle_threshold_m"].as<double>();

        // Video recording parameters from shared YAML
        const YAML::Node rec_cfg = shared_cfg["video_recorder"];
        const bool enable_recording = rec_cfg["enable_recording"].as<bool>();
        const std::string record_dir = rec_cfg["record_dir"].as<std::string>();
        const std::string record_prefix = rec_cfg["record_prefix"].as<std::string>();
        const double record_fps = rec_cfg["record_fps"].as<double>();

        // Load camera dimensions once at startup instead of on every frame.
        YAML::Node cfg_node = YAML::LoadFile(config_path);
        image_width_ = cfg_node["image_width"].as<int>();
        image_height_ = cfg_node["image_height"].as<int>();

        // Initialize timestamped video recorder if enabled
        if (enable_recording)
        {
            const std::string timestamp_str = getCurrentDateTimeString();
            const std::string record_output_path =
                record_dir + "/" + record_prefix + "_" + timestamp_str + ".mp4";

            recorder_.initRecorder(
                record_output_path,
                image_width_,
                image_height_,
                record_fps);
        }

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
            mask_topic,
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

    ~ObstacleDetectionNode() override
    {
        stopRecording();
    }

    void stopRecording()
    {
        recorder_.terminateRecorder();
    }

private:
    struct StampedImage
    {
        rclcpp::Time stamp;
        cv::Mat image;
    };

    // ==================================================
    // HELPER: FORMAT CURRENT SYSTEM DATE & TIME
    // ==================================================

    static std::string getCurrentDateTimeString()
    {
        const auto now = std::chrono::system_clock::now();
        const std::time_t now_time_t = std::chrono::system_clock::to_time_t(now);

        std::tm local_tm{};
        localtime_r(&now_time_t, &local_tm);

        std::ostringstream oss;
        oss << std::put_time(&local_tm, "%Y-%m-%d_%H-%M-%S");
        return oss.str();
    }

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

        if (!detectRoad(road_plane_, XYZ_cam))
        {
            RCLCPP_WARN_THROTTLE(
                this->get_logger(),
                *this->get_clock(),
                2000,
                "Road plane detection failed on current frame.");
            return;
        }

        detectObstacles(
            XYZ_cam,
            road_plane_,
            obstacleTreshold_,
            heightMap_,
            obstacleMask_,
            upDirecton);

        const rclcpp::Time map_stamp(msg->header.stamp);
        cv::Mat matched_frame;
        double best_diff = std::numeric_limits<double>::max();

        {
            // Protected by buffer_mutex_ while cameraCallback writes concurrently
            std::lock_guard<std::mutex> lock(buffer_mutex_);

            auto best_it = image_buffer_.end();
            for (auto it = image_buffer_.begin(); it != image_buffer_.end(); ++it)
            {
                const double diff = std::abs((map_stamp - it->stamp).seconds());
                if (diff < best_diff)
                {
                    best_diff = diff;
                    best_it = it;
                }
            }

            if (best_it != image_buffer_.end() && best_diff <= max_time_diff_sec_)
            {
                matched_frame = best_it->image.clone();
                image_buffer_.erase(image_buffer_.begin(), std::next(best_it));
            }
        }

        if (matched_frame.empty())
        {
            RCLCPP_WARN_THROTTLE(
                this->get_logger(),
                *this->get_clock(),
                2000,
                "No camera frame matched /pixel_3d timestamp %.3f (closest diff: %.3f s)",
                map_stamp.seconds(),
                best_diff);
            return;
        }

        drawDetectedObstacles(obstacleMask_, matched_frame);
        recorder_.recordFrame(matched_frame);

        cv::imshow("Visual Debug - Detected Obstacles", matched_frame);
        cv::waitKey(1);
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

        {
            // Protected by buffer_mutex_ while pointMapCallback reads concurrently
            std::lock_guard<std::mutex> lock(buffer_mutex_);

            image_buffer_.push_back(StampedImage{cam_stamp, std::move(frame_bgr)});

            while (image_buffer_.size() > max_buffer_size_)
            {
                image_buffer_.pop_front();
            }
        }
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
    std::deque<StampedImage> image_buffer_;
    double max_time_diff_sec_ = 0.05;
    size_t max_buffer_size_ = 60;

    // ==================================================
    // VIDEO RECORDER MEMBER
    // ==================================================

    obstacle_detection::VideoRecorder recorder_;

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

    node->stopRecording();
    cv::destroyAllWindows();

    rclcpp::shutdown();

    return 0;
}