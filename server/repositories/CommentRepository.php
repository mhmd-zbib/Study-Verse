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
        $sql = "SELECT * FROM comments WHERE post_id = $post_id ORDER BY created_at ASC";
        $result = mysqli_query($conn, $sql);
        $comments = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $comments[] = $row;
        }
        return new CommentListResponse($comments);
    }
}
