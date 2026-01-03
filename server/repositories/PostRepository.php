<?php
require_once __DIR__ . '/../config.php';

class PostRepository {
    public function create($user_id, $content) {
        global $conn;
        $user_id = intval($user_id);
        $content = mysqli_real_escape_string($conn, $content);
        $sql = "INSERT INTO posts (user_id, content, created_at, updated_at) VALUES ($user_id, '$content', NOW(), NOW())";
        if (mysqli_query($conn, $sql)) {
            return mysqli_insert_id($conn);
        }
        return null;
    }

    public function get($id) {
        global $conn;
        $id = intval($id);
        $sql = "SELECT p.*, u.username, u.email, es.upvotes, es.downvotes, es.shares, es.comments
                FROM posts p
                JOIN users u ON p.user_id = u.id
                LEFT JOIN engagementstats es ON p.id = es.post_id
                WHERE p.id = $id";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return $row;
        }
        return null;
    }

    public function update($id, $content) {
        global $conn;
        $id = intval($id);
        $content = mysqli_real_escape_string($conn, $content);
        $sql = "UPDATE posts SET content = '$content', updated_at = NOW() WHERE id = $id";
        return mysqli_query($conn, $sql);
    }

    public function delete($id) {
        global $conn;
        $id = intval($id);
        $sql = "DELETE FROM posts WHERE id = $id";
        return mysqli_query($conn, $sql);
    }

    public function list($user_id = null) {
        global $conn;
        $where = '';
        if ($user_id !== null) {
            $user_id = intval($user_id);
            $where = "WHERE p.user_id = $user_id";
        }
        $sql = "SELECT p.*, u.username, u.email, es.upvotes, es.downvotes, es.shares, es.comments
                FROM posts p
                JOIN users u ON p.user_id = u.id
                LEFT JOIN engagementstats es ON p.id = es.post_id
                $where
                ORDER BY p.created_at DESC";
        $result = mysqli_query($conn, $sql);
        $posts = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $posts[] = $row;
        }
        return $posts;
    }
}
