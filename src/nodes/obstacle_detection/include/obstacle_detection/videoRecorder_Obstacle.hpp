#pragma once

#include <cstddef>
#include <mutex>
#include <string>

#include <opencv2/core.hpp>
#include <opencv2/videoio.hpp>

namespace obstacle_detection
{

    class VideoRecorder
    {
    public:
        VideoRecorder() = default;
        ~VideoRecorder();

        // Prevent accidental copying of mutex and VideoWriter state
        VideoRecorder(const VideoRecorder &) = delete;
        VideoRecorder &operator=(const VideoRecorder &) = delete;

        // 1. Opens the output video stream and creates parent directories if needed
        bool initRecorder(
            const std::string &outputPath,
            int width,
            int height,
            double fps);

        // 2. Appends a single BGR frame (must match initialized width and height)
        void recordFrame(const cv::Mat &frame);

        // 3. Flushes buffers and finalizes the video file container
        void terminateRecorder();

        bool isRecording() const;
        std::size_t getFrameCount() const;

    private:
        mutable std::mutex mutex_;
        cv::VideoWriter writer_;

        std::string output_path_;
        int width_ = 0;
        int height_ = 0;
        std::size_t frame_count_ = 0;
    };

} // namespace obstacle_detection