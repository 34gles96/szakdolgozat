#include <algorithm>
#include <string>
#include <opencv2/core.hpp>
#include <vector>
#include <random>
#include <cmath>
#include <opencv2/opencv.hpp>
#include <iostream>
#include <limits>
#include <stdexcept>

#include "detectObstacles.hpp"
#include "fitLanePoly.hpp"

struct PlaneFitResult
{
    cv::Vec3d centroid;    // Inlier centroid
    cv::Vec3d normal;      // Unit plane normal
    double offset;         // Plane: n^T * p + offset = 0
    cv::Vec3d eigenvalues; // Descending order
    double orthogonalRmse; // sqrt(lambda_min)
    double planarityRatio; // lambda_min / lambda_middle
};

// forward declaration
PlaneFitResult refinePlaneFromInliers(
    const std::vector<cv::Vec3d> &inliers,
    const cv::Vec3d &upDirection);

bool detectRoad(
    RoadPlane &rp,
    const cv::Mat_<cv::Vec3d> &XYZ_cam)
{
    // =========================================================
    // 1. Extract relevant point cloud (subsampled by stride)
    // =========================================================

    if (XYZ_cam.empty())
        return false;

    constexpr double minRoadDepth = 3.0;
    constexpr double maxRoadDepth = 14.0;

    // Central image ROI.
    const int roiX = XYZ_cam.cols / 4;
    const int roiY = XYZ_cam.rows / 2;
    const int roiW = XYZ_cam.cols / 2;
    const int roiH = XYZ_cam.rows - roiY;

    const cv::Rect roadROI(roiX, roiY, roiW, roiH);

    const std::vector<cv::Vec3d> pointCloud = matToVector(
        XYZ_cam,
        roadROI,
        minRoadDepth,
        maxRoadDepth);

    if (pointCloud.size() < 3)
        return false;

    // =========================================================
    // 2. RANSAC configuration
    // =========================================================

    std::mt19937 rng(42);

    std::uniform_int_distribution<size_t> pointSelector(
        0,
        pointCloud.size() - 1);

    constexpr int iterations = 80;
    constexpr double threshold_road = 0.03;

    // Camera coordinate frame: Y points downward.
    const cv::Vec3d up_cam(0.0, -1.0, 0.0);

    // =========================================================
    // 3. Find best plane model (scalar counting, zero allocations)
    // =========================================================

    int bestInlierCount = 0;
    cv::Vec3d bestNormal(0.0, -1.0, 0.0);
    double bestD = 0.0;

    for (int i = 0; i < iterations; ++i)
    {
        // -----------------------------------------------------
        // 3.1 Randomly select three points
        // -----------------------------------------------------

        const size_t a = pointSelector(rng);
        const size_t b = pointSelector(rng);
        const size_t c = pointSelector(rng);

        if (a == b || a == c || b == c)
            continue;

        const cv::Vec3d &p1 = pointCloud[a];
        const cv::Vec3d &p2 = pointCloud[b];
        const cv::Vec3d &p3 = pointCloud[c];

        // -----------------------------------------------------
        // 3.2 Calculate candidate plane normal
        // -----------------------------------------------------

        const cv::Vec3d v1 = p1 - p2;
        const cv::Vec3d v2 = p1 - p3;

        cv::Vec3d normal = v1.cross(v2);

        const double normalMagnitude = cv::norm(normal);

        if (normalMagnitude < 1e-9)
            continue;

        normal /= normalMagnitude;

        // -----------------------------------------------------
        // 3.3 Orient normal toward upward direction
        // -----------------------------------------------------

        if (normal.dot(up_cam) < 0.0)
            normal *= -1.0;

        // Reject approximately vertical surfaces.
        if (normal.dot(up_cam) < 0.80)
            continue;

        // -----------------------------------------------------
        // 3.4 Calculate candidate plane offset & count inliers
        // -----------------------------------------------------

        const double d = -normal.dot(p1);
        const double nx = normal[0];
        const double ny = normal[1];
        const double nz = normal[2];

        int inlierCount = 0;

        for (const auto &point : pointCloud)
        {
            const double distance =
                std::abs(nx * point[0] + ny * point[1] + nz * point[2] + d);

            if (distance < threshold_road)
                ++inlierCount;
        }

        // -----------------------------------------------------
        // 3.5 Update best plane parameters
        // -----------------------------------------------------

        if (inlierCount > bestInlierCount)
        {
            bestInlierCount = inlierCount;
            bestNormal = normal;
            bestD = d;
        }
    }

    // =========================================================
    // 4. Collect best consensus set once & check RANSAC result
    // =========================================================

    constexpr size_t minInlierCount = 100;

    if (static_cast<size_t>(bestInlierCount) < minInlierCount)
        return false;

    std::vector<cv::Vec3d> bestInliers;
    bestInliers.reserve(bestInlierCount);

    const double bnx = bestNormal[0];
    const double bny = bestNormal[1];
    const double bnz = bestNormal[2];

    for (const auto &point : pointCloud)
    {
        const double distance =
            std::abs(bnx * point[0] + bny * point[1] + bnz * point[2] + bestD);

        if (distance < threshold_road)
        {
            bestInliers.push_back(point);
        }
    }

    // =========================================================
    // 5. Refine best candidate using orthogonal least squares
    // =========================================================

    try
    {
        const PlaneFitResult refinedPlane =
            refinePlaneFromInliers(bestInliers, up_cam);

        // Update final road-plane parameters.
        rp.normal = refinedPlane.normal;
        rp.d = refinedPlane.offset;

        // Optional diagnostic information.
        std::cout
            << "RANSAC inliers: " << bestInliers.size()
            << "\nOrthogonal RMSE: "
            << refinedPlane.orthogonalRmse
            << "\nPlanarity ratio: "
            << refinedPlane.planarityRatio
            << "\n";
    }
    catch (const std::exception &e)
    {
        std::cerr
            << "Road plane refinement failed: "
            << e.what() << "\n";

        return false;
    }

    return true;
}

// HELPER
std::vector<cv::Vec3d> matToVector(
    const cv::Mat_<cv::Vec3d> &pointCloud,
    const cv::Rect &roi,
    double minDepth,
    double maxDepth)
{
    constexpr int stride = 4;

    std::vector<cv::Vec3d> points;

    // Limit ROI to actual matrix boundaries
    const cv::Rect bounds(
        0, 0, pointCloud.cols, pointCloud.rows);

    const cv::Rect validROI = roi & bounds;

    points.reserve(
        (validROI.width / stride + 1) *
        (validROI.height / stride + 1));

    for (int y = validROI.y;
         y < validROI.y + validROI.height;
         y += stride)
    {
        for (int x = validROI.x;
             x < validROI.x + validROI.width;
             x += stride)
        {
            const cv::Vec3d &p = pointCloud(y, x);

            // Skip invalid reconstructed 3D points
            if (!std::isfinite(p[0]) ||
                !std::isfinite(p[1]) ||
                !std::isfinite(p[2]) ||
                p[2] < minDepth ||
                p[2] > maxDepth)
            {
                continue;
            }

            points.push_back(p);
        }
    }

    return points;
}

void detectObstacles(const cv::Mat_<cv::Vec3d> &XYZ_cam,
                     const RoadPlane &roadplane,
                     const double obstacleTreshold,
                     cv::Mat1d &heightMap,
                     cv::Mat1b &ObstacleMast,
                     const cv::Vec3d &upDirecton)
{

    heightMap = cv::Mat1d(
        XYZ_cam.size(),
        std::numeric_limits<double>::quiet_NaN());

    ObstacleMast = cv::Mat1b::zeros(XYZ_cam.size());

    // Normalize upward direction
    const double upNorm = cv::norm(upDirecton);

    if (upNorm < 1e-9)
        throw std::runtime_error("Invalid upward vector");

    const cv::Vec3d unitUp = upDirecton / upNorm;

    const double denominator = roadplane.normal.dot(unitUp); // due to expression of calc of vetical height

    if (std::abs(denominator) < 1e-6) // safety guard
        throw std::runtime_error("Invalid road-plane orientation");

    // Examine every image pixel
    for (int y = 0; y < XYZ_cam.rows; ++y)
    {
        for (int x = 0; x < XYZ_cam.cols; ++x)
        {
            const cv::Vec3d &point = XYZ_cam(y, x);

            // Reject invalid reconstructed points
            if (!std::isfinite(point[0]) ||
                !std::isfinite(point[1]) ||
                !std::isfinite(point[2]) ||
                point[2] <= 0.0)
            {
                continue;
            }

            constexpr double minObstacleDepth = 0.5;
            constexpr double maxObstacleDepth = 20.0;
            constexpr double maxObstacleHeight = 2.2; // Reject overhead/horizon spikes

            if (point[2] < minObstacleDepth ||
                point[2] > maxObstacleDepth)
            {
                continue;
            }

            // Vertical height above road in meters
            const double height =
                (roadplane.normal.dot(point) + roadplane.d) / denominator;

            heightMap(y, x) = height;

            // Classify potential obstacle pixels if (height > heightThreshold)

            if (height > obstacleTreshold && height < maxObstacleHeight)
            {
                ObstacleMast(y, x) = 255;
            }
        }
    }
}

void drawDetectedObstacles(
    const cv::Mat1b &obstacleMask,
    cv::Mat &leftImage)
{
    // safety guard
    if (obstacleMask.empty() ||
        leftImage.empty() ||
        obstacleMask.size() != leftImage.size())
        return;

    cv::Mat labels;
    cv::Mat stats;
    cv::Mat centroids;

    cv::Mat1b cleanMask;
    const cv::Mat openKernel =
        cv::getStructuringElement(cv::MORPH_RECT, cv::Size(3, 3));
    cv::morphologyEx(obstacleMask, cleanMask, cv::MORPH_OPEN, openKernel);

    int numComponents = cv::connectedComponentsWithStats(
        obstacleMask,
        labels,
        stats,
        centroids,
        8,
        CV_32S);

    // ============= CONFIG TYPES ===============
    constexpr int minArea = 300; // Raised from 150
    constexpr int maxBoxes = 15;
    constexpr int minWidth = 10;  // Raised from 6
    constexpr int minHeight = 15; // Rejects 6-10 px horizontal scanline artifact
    constexpr int maxWidth = 400; // Reject wide road-plane artifacts (~47% of 1280 px width)

    struct Region
    {
        int id;
        cv::Rect box;
        int area;
    };

    std::vector<Region> regions;

    // ===================================

    // ===== PROCESING STATS OF OBSTACLES ======
    // Start at 1 because label 0 is background.
    for (int id = 1; id < numComponents; ++id)
    {
        int x = stats.at<int>(id, cv::CC_STAT_LEFT);
        int y = stats.at<int>(id, cv::CC_STAT_TOP);

        int width =
            stats.at<int>(id, cv::CC_STAT_WIDTH);

        int height =
            stats.at<int>(id, cv::CC_STAT_HEIGHT);

        int area =
            stats.at<int>(id, cv::CC_STAT_AREA);

        // Ignore very small regions
        if (area < minArea ||
            width < minWidth ||
            width > maxWidth ||
            height < minHeight)
            continue;

        // Ignore regions entirely above the image midpoint
        if (y + height < leftImage.rows / 2)
            continue;

        regions.push_back({id,
                           cv::Rect(x, y, width, height),
                           area});
    }

    // =====================================================================

    // Sort regions by number of detected obstacle pixels
    std::sort(
        regions.begin(),
        regions.end(),
        [](const Region &a, const Region &b)
        {
            return a.area > b.area;
        });

    // Color-blind-friendly palette (OpenCV uses BGR)
    const cv::Scalar boxColor(178, 114, 0); // Blue
    const cv::Scalar labelBg(66, 228, 240); // Yellow
    const cv::Scalar textColor(0, 0, 0);    // Black

    // Draw only the largest regions
    int count = std::min(
        maxBoxes,
        static_cast<int>(regions.size()));

    for (int i = 0; i < count; ++i)
    {
        const Region &region = regions[i];
        const cv::Rect &boundingBox = region.box;

        // ===============.  Draw bounding box with dark outer border ======

        // Draw bounding box
        cv::rectangle(
            leftImage,
            boundingBox,
            cv::Scalar(178, 114, 0), // blue
            2);

        // Simple label text
        std::string label =
            "# " + std::to_string(region.id);

        const int font = cv::FONT_HERSHEY_SIMPLEX;
        const double fontScale = 0.45;
        const int thickness = 1;
        const int padding = 3;

        int baseline = 0;

        cv::Size textSize = cv::getTextSize(
            label,
            font,
            fontScale,
            thickness,
            &baseline);

        int labelW = textSize.width + 2 * padding;
        int labelH = textSize.height + baseline + 2 * padding;

        // Put label above box if possible, otherwise slightly inside
        int labelX = boundingBox.x;
        int labelY = boundingBox.y - labelH - 2;

        if (labelY < 0)
            labelY = boundingBox.y + 2;

        labelX = std::clamp(
            labelX,
            0,
            leftImage.cols - labelW);

        labelY = std::clamp(
            labelY,
            0,
            leftImage.rows - labelH);

        // Light simple background
        cv::rectangle(
            leftImage,
            cv::Rect(labelX, labelY, labelW, labelH),
            cv::Scalar(230, 230, 230), // light gray
            cv::FILLED);

        // Thin border around label
        cv::rectangle(
            leftImage,
            cv::Rect(labelX, labelY, labelW, labelH),
            cv::Scalar(80, 80, 80),
            1);

        // Normal black text
        cv::putText(
            leftImage,
            label,
            cv::Point(
                labelX + padding,
                labelY + padding + textSize.height),
            font,
            fontScale,
            cv::Scalar(0, 0, 0),
            thickness,
            cv::LINE_AA);

        std::cout
            << "Region " << region.id
            << " | Area: " << region.area << " pixels"
            << " | Position: (" << boundingBox.x
            << ", " << boundingBox.y << ")"
            << "\n";
    }
}

void filterObstaclesToLane(
    const cv::Mat_<cv::Vec3d> &XYZ_cam,
    cv::Mat1b &obstacleMask,
    const LanePolynomial &roadPoly,
    double laneWidth)
{
    CV_Assert(XYZ_cam.size() == obstacleMask.size());
    CV_Assert(laneWidth > 0.0);

    for (int y = 0; y < XYZ_cam.rows; ++y)
    {
        for (int x = 0; x < XYZ_cam.cols; ++x)
        {
            // Only process previously detected obstacle pixels
            if (obstacleMask(y, x) == 0)
                continue;

            const cv::Vec3d &point = XYZ_cam(y, x);

            const double X = point[0];
            const double Z = point[2];

            if (!std::isfinite(X) ||
                !std::isfinite(Z) ||
                Z <= 0.0)
            {
                obstacleMask(y, x) = 0;
                continue;
            }

            // Evaluate white road-line polynomial at depth Z
            const double whiteLineX =
                roadPoly.a2 * Z * Z + roadPoly.a1 * Z + roadPoly.a0;

            if (!std::isfinite(whiteLineX))
            {
                obstacleMask(y, x) = 0;
                continue;
            }

            double minX;
            double maxX;

            if (!roadPoly.is_left_lane)
            {
                minX = whiteLineX - laneWidth;
                maxX = whiteLineX;
            }
            else
            {
                minX = whiteLineX;
                maxX = whiteLineX + laneWidth;
            }

            // Reject detected obstacle pixels outside the lane
            if (X < minX || X > maxX)
            {
                obstacleMask(y, x) = 0;
            }
        }
    }
}

PlaneFitResult refinePlaneFromInliers(
    const std::vector<cv::Vec3d> &inliers,
    const cv::Vec3d &upDirection)
{
    if (inliers.size() < 3)
        throw std::invalid_argument("Need at least 3 inlier points");

    const double N = static_cast<double>(inliers.size());

    // =========================================================
    // 1. Calculate centroid of RANSAC inliers
    // =========================================================

    cv::Vec3d centroid(0.0, 0.0, 0.0);

    for (const auto &p : inliers)
        centroid += p;

    centroid *= (1.0 / N);

    // =========================================================
    // 2. Calculate covariance matrix
    // =========================================================

    cv::Mat C = cv::Mat::zeros(3, 3, CV_64F);

    for (const auto &p : inliers)
    {
        const cv::Vec3d q = p - centroid;

        for (int r = 0; r < 3; ++r)
        {
            for (int col = 0; col < 3; ++col)
            {
                C.at<double>(r, col) += q[r] * q[col];
            }
        }
    }

    C *= (1.0 / N);

    // =========================================================
    // 3. Remove floating-point asymmetry
    // =========================================================

    for (int r = 0; r < 3; ++r)
    {
        for (int col = r + 1; col < 3; ++col)
        {
            const double avg = 0.5 *
                               (C.at<double>(r, col) +
                                C.at<double>(col, r));

            C.at<double>(r, col) = avg;
            C.at<double>(col, r) = avg;
        }
    }

    // =========================================================
    // 4. Eigenvalue decomposition: C*v = lambda*v
    // =========================================================

    cv::Mat eigenvalues;
    cv::Mat eigenvectors;

    if (!cv::eigen(C, eigenvalues, eigenvectors))
        throw std::runtime_error("cv::eigen() failed");

    const cv::Mat evalRow = eigenvalues.reshape(1, 1);

    double lambdaMax = evalRow.at<double>(0, 0);
    double lambdaMid = evalRow.at<double>(0, 1);
    double lambdaMin = evalRow.at<double>(0, 2);

    if (!std::isfinite(lambdaMax) ||
        !std::isfinite(lambdaMid) ||
        !std::isfinite(lambdaMin))
    {
        throw std::runtime_error("Non-finite covariance eigenvalue");
    }

    if (lambdaMax <= 0.0)
        throw std::runtime_error("Degenerate point cloud");

    constexpr double rankTolerance = 1e-10;

    if (lambdaMid <= rankTolerance * lambdaMax)
    {
        throw std::runtime_error(
            "Points are collinear or nearly collinear; plane is not unique");
    }

    if (lambdaMin < -1e-10 * lambdaMax)
        throw std::runtime_error("Covariance matrix is not numerically PSD");

    lambdaMin = std::max(0.0, lambdaMin);

    // =========================================================
    // 5. Extract eigenvector corresponding to smallest eigenvalue
    // =========================================================

    // OpenCV stores eigenvectors as ROWS,
    // in descending eigenvalue order.

    cv::Vec3d normal(
        eigenvectors.at<double>(2, 0),
        eigenvectors.at<double>(2, 1),
        eigenvectors.at<double>(2, 2));

    const double normalNorm = cv::norm(normal);

    if (!std::isfinite(normalNorm) || normalNorm <= 1e-12)
        throw std::runtime_error("Invalid eigenvector returned by cv::eigen()");

    normal *= (1.0 / normalNorm);

    // =========================================================
    // 6. Orient normal toward upward direction
    // =========================================================

    const double upNorm = cv::norm(upDirection);

    if (!std::isfinite(upNorm) || upNorm < 1e-12)
        throw std::invalid_argument("Invalid upward direction");

    const cv::Vec3d unitUp = upDirection / upNorm;

    if (normal.dot(unitUp) < 0.0)
        normal *= -1.0;

    // =========================================================
    // 7. Calculate plane offset
    // =========================================================

    const double offset = -normal.dot(centroid);

    // =========================================================
    // 8. Prepare result
    // =========================================================

    PlaneFitResult result;

    result.centroid = centroid;
    result.normal = normal;
    result.offset = offset;

    result.eigenvalues = cv::Vec3d(
        lambdaMax,
        lambdaMid,
        lambdaMin);

    result.orthogonalRmse = std::sqrt(lambdaMin);
    result.planarityRatio = lambdaMin / lambdaMid;

    return result;
}
