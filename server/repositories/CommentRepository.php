<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/CommentListResponse.php';
require_once __DIR__ . '/../dtos/CommentCreateResponse.php';

class CommentRepository {
    public function create($post_id, $user_id, $content): CommentCreateResponse {
        global $conn;
        $post_id = intval($post_id);
        $user_id = intval($user_id);
        $content = mysqli_real_escape_string($conn, $content);
        $sql = "INSERT INTO comments (post_id, user_id, content, created_at) VALUES ($post_id, $user_id, '$content', NOW())";
        if (mysqli_query($conn, $sql)) {
            // Update engagement_stats comment count
            $updateStats = "INSERT INTO engagement_stats (post_id, comments) 
                           VALUES ($post_id, 1) 
                           ON DUPLICATE KEY UPDATE comments = comments + 1";
            mysqli_query($conn, $updateStats);
            
            $comment = [
                'id' => mysqli_insert_id($conn),
                'post_id' => $post_id,
                'user_id' => $user_id,
                'content' => $content,
                'created_at' => date('Y-m-d H:i:s')
            ];
            return new CommentCreateResponse($comment);
        }
        throw new Exception('Failed to create comment.');
    }

    public function list($post_id) {
        global $conn;
        $post_id = intval($post_id);
        $sql = "SELECT c.*, u.username, u.email 
                FROM comments c 
                JOIN users u ON c.user_id = u.id 
                WHERE c.post_id = $post_id 
                ORDER BY c.created_at ASC";
        $result = mysqli_query($conn, $sql);
        
        if (!$result) {
            error_log("CommentRepository::list SQL Error: " . mysqli_error($conn));
            error_log("SQL: " . $sql);
        }
        
        $comments = [];
        while ($row = mysqli_fetch_assoc($result)) {
            error_log("Comment row: " . json_encode($row));
            $comments[] = $row;
        }
        return new CommentListResponse($comments);
    }
}
