<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';

class EngagementRepository {
        // Get users who voted for a post, optionally filtered by type
        public function listVoters($post_id, $type = null) {
            global $conn;
            $post_id = intval($post_id);
            $typeSql = '';
            if ($type === 'upvote' || $type === 'downvote') {
                $typeSql = " AND ue.type = '" . mysqli_real_escape_string($conn, $type) . "'";
            }
            $sql = "SELECT ue.user_id, u.username, u.email, ue.type, ue.created_at
                    FROM user_engagement ue
                    JOIN users u ON ue.user_id = u.id
                    WHERE ue.post_id = $post_id $typeSql
                    ORDER BY ue.created_at ASC";
            $result = mysqli_query($conn, $sql);
            $voters = [];
            while ($row = mysqli_fetch_assoc($result)) {
                $voters[] = [
                    'user_id' => $row['user_id'],
                    'username' => $row['username'],
                    'email' => $row['email'],
                    'vote' => $row['type'],
                    'voted_at' => $row['created_at']
                ];
            }
            return $voters;
        }
    public function upvote($post_id, $user_id): ApiResponse {
        global $conn;
        $post_id = intval($post_id);
        $user_id = intval($user_id);
        // Check if user already upvoted
        $check = mysqli_query($conn, "SELECT * FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'upvote'");
        if (mysqli_fetch_assoc($check)) {
            // Remove upvote (toggle off)
            mysqli_query($conn, "DELETE FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'upvote'");
            mysqli_query($conn, "UPDATE engagement_stats SET upvotes = GREATEST(upvotes - 1, 0) WHERE post_id = $post_id");
            return new ApiResponse('success', 'Upvote removed.');
        }
        // Check if user has a downvote to remove
        $checkDownvote = mysqli_query($conn, "SELECT * FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'downvote'");
        if (mysqli_fetch_assoc($checkDownvote)) {
            mysqli_query($conn, "DELETE FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'downvote'");
            mysqli_query($conn, "UPDATE engagement_stats SET downvotes = GREATEST(downvotes - 1, 0) WHERE post_id = $post_id");
        }
        // Add upvote
        $sqlStats = "INSERT INTO engagement_stats (post_id, upvotes, downvotes) VALUES ($post_id, 1, 0) ON DUPLICATE KEY UPDATE upvotes = upvotes + 1";
        $resultStats = mysqli_query($conn, $sqlStats);
        $sqlUserEng = "INSERT INTO user_engagement (user_id, post_id, type, created_at) VALUES ($user_id, $post_id, 'upvote', NOW())";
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
        // Check if user already downvoted
        $check = mysqli_query($conn, "SELECT * FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'downvote'");
        if (mysqli_fetch_assoc($check)) {
            // Remove downvote (toggle off)
            mysqli_query($conn, "DELETE FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'downvote'");
            mysqli_query($conn, "UPDATE engagement_stats SET downvotes = GREATEST(downvotes - 1, 0) WHERE post_id = $post_id");
            return new ApiResponse('success', 'Downvote removed.');
        }
        // Check if user has an upvote to remove
        $checkUpvote = mysqli_query($conn, "SELECT * FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'upvote'");
        if (mysqli_fetch_assoc($checkUpvote)) {
            mysqli_query($conn, "DELETE FROM user_engagement WHERE user_id = $user_id AND post_id = $post_id AND type = 'upvote'");
            mysqli_query($conn, "UPDATE engagement_stats SET upvotes = GREATEST(upvotes - 1, 0) WHERE post_id = $post_id");
        }
        // Add downvote
        $sqlStats = "INSERT INTO engagement_stats (post_id, upvotes, downvotes) VALUES ($post_id, 0, 1) ON DUPLICATE KEY UPDATE downvotes = downvotes + 1";
        $resultStats = mysqli_query($conn, $sqlStats);
        $sqlUserEng = "INSERT INTO user_engagement (user_id, post_id, type, created_at) VALUES ($user_id, $post_id, 'downvote', NOW())";
        $resultUserEng = mysqli_query($conn, $sqlUserEng);
        if ($resultStats && $resultUserEng) {
            return new ApiResponse('success', 'Downvoted successfully.');
        }
        return new ApiResponse('error', 'Failed to downvote.');
    }
}
