<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';

class EngagementRepository {
    public function upvote($post_id, $user_id): ApiResponse {
        global $conn;
        $post_id = intval($post_id);
        $user_id = intval($user_id);
        $sqlStats = "INSERT INTO engagement_stats (post_id, upvotes, downvotes) VALUES ($post_id, 1, 0) ON DUPLICATE KEY UPDATE upvotes = upvotes + 1";
        $resultStats = mysqli_query($conn, $sqlStats);
        $sqlUserEng = "INSERT INTO user_engagement (user_id, post_id, type, created_at) VALUES ($user_id, $post_id, 'like', NOW())";
        $resultUserEng = mysqli_query($conn, $sqlUserEng);
        if ($resultStats && $resultUserEng) {
            return new ApiResponse('success', 'Upvoted successfully.');
        }
        return new ApiResponse('error', 'Failed to upvote.');
    }

    public function downvote($post_id, $user_id): ApiResponse {
        global $conn;
        $post_id = intval($post_id);
        $user_id = intval($user_id);
        $sqlStats = "INSERT INTO engagement_stats (post_id, upvotes, downvotes) VALUES ($post_id, 0, 1) ON DUPLICATE KEY UPDATE downvotes = downvotes + 1";
        $resultStats = mysqli_query($conn, $sqlStats);
        $sqlUserEng = "INSERT INTO user_engagement (user_id, post_id, type, created_at) VALUES ($user_id, $post_id, 'dislike', NOW())";
        $resultUserEng = mysqli_query($conn, $sqlUserEng);
        if ($resultStats && $resultUserEng) {
            return new ApiResponse('success', 'Downvoted successfully.');
        }
        return new ApiResponse('error', 'Failed to downvote.');
    }
}
