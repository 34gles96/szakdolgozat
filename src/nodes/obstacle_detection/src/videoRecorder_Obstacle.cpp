#include "obstacle_detection/videoRecorder_Obstacle.hpp"

#include <filesystem>
#include <iostream>
#include <system_error>

namespace obstacle_detection
{

    VideoRecorder::~VideoRecorder()
    {
        terminateRecorder();
    }

    // ==================================================
    // 1. INITIALIZE VIDEO RECORDER
    // ==================================================

    bool VideoRecorder::initRecorder(
        const std::string &outputPath,
        int width,
        int height,
        double fps)
    {
        std::lock_guard<std::mutex> lock(mutex_);

        if (writer_.isOpened())
        {
            writer_.release();
        }

        if (width <= 0 || height <= 0 || fps <= 0.0)
        {
            std::cerr
                << "[VideoRecorder] Invalid parameters: "
                << width << "x" << height << " @ " << fps << " FPS\n";
            return false;
        }

        const std::filesystem::path filePath(outputPath);
        if (filePath.has_parent_path())
        {
            std::error_code ec;
            std::filesystem::create_directories(filePath.parent_path(), ec);
            if (ec)
            {
                std::cerr
                    << "[VideoRecorder] Failed to create directory '"
                    << filePath.parent_path().string()
                    << "': " << ec.message() << "\n";
                return false;
            }
        }

        const int fourcc = cv::VideoWriter::fourcc('m', 'p', '4', 'v');
        const cv::Size frameSize(width, height);

        writer_.open(outputPath, fourcc, fps, frameSize, true);

        if (!writer_.isOpened())
        {
            std::cerr
                << "[VideoRecorder] Failed to open VideoWriter at '"
                << outputPath << "'\n";
            return false;
        }

        output_path_ = outputPath;
        width_ = width;
        height_ = height;
        frame_count_ = 0;

        std::cout
            << "[VideoRecorder] Recording started: '" << output_path_
            << "' (" << width_ << "x" << height_ << " @ " << fps << " FPS)\n";

        return true;
    }

    // ==================================================
    // 2. RECORD SINGLE ANNOTATED FRAME
    // ==================================================

    void VideoRecorder::recordFrame(const cv::Mat &frame)
    {
        std::lock_guard<std::mutex> lock(mutex_);

        if (!writer_.isOpened() || frame.empty())
        {
            return;
        }

        if (frame.cols != width_ || frame.rows != height_ || frame.type() != CV_8UC3)
        {
            std::cerr
                << "[VideoRecorder] Frame format mismatch (got "
                << frame.cols << "x" << frame.rows
                << ", expected " << width_ << "x" << height_ << " CV_8UC3)\n";
            return;
        }

        writer_.write(frame);
        ++frame_count_;
    }

    // ==================================================
    // 3. TERMINATE & FINALIZE VIDEO FILE
    // ==================================================

    void VideoRecorder::terminateRecorder()
    {
        std::lock_guard<std::mutex> lock(mutex_);

        if (writer_.isOpened())
        {
            writer_.release();
            std::cout
                << "[VideoRecorder] Saved and closed '" << output_path_
                << "' (" << frame_count_ << " frames written)\n";
        }
    }

    bool VideoRecorder::isRecording() const
    {
        std::lock_guard<std::mutex> lock(mutex_);
        return writer_.isOpened();
    }

    std::size_t VideoRecorder::getFrameCount() const
    {
        std::lock_guard<std::mutex> lock(mutex_);
        return frame_count_;
    }

} // namespace obstacle_detection