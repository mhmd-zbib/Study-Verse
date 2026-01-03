<?php
require_once __DIR__ . '/../config.php';
require_once __DIR__ . '/../dtos/PostCreateResponse.php';
require_once __DIR__ . '/../dtos/PostGetResponse.php';
require_once __DIR__ . '/../dtos/PostListResponse.php';
require_once __DIR__ . '/../dtos/PostUpdateResponse.php';
require_once __DIR__ . '/../dtos/PostDeleteResponse.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';

class PostRepository
{
    public function create($user_id, $content): ?PostCreateResponse
    {
        global $conn;
        $user_id = intval($user_id);
        $content = mysqli_real_escape_string($conn, $content);
        $sql = "INSERT INTO posts (user_id, content, created_at, updated_at) VALUES ($user_id, '$content', NOW(), NOW())";
        if (mysqli_query($conn, $sql)) {
            $post_id = mysqli_insert_id($conn);
            $post = $this->get($post_id);
            return new PostCreateResponse('success', $post->post, 'Post created successfully.');
        }
        return null;
    }

    public function get($id): ?PostGetResponse
    {
        global $conn;
        $id = intval($id);
        $sql = "SELECT p.*, u.username, u.email, es.upvotes, es.downvotes, es.shares, es.comments
                FROM posts p
                JOIN users u ON p.user_id = u.id
                LEFT JOIN engagementstats es ON p.id = es.post_id
                WHERE p.id = $id";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return new PostGetResponse('success', $row, 'Post fetched successfully.');
        }
        return null;
    }

    public function update($id, $content): ?PostUpdateResponse
    {
        global $conn;
        $id = intval($id);
        $content = mysqli_real_escape_string($conn, $content);
        $sql = "UPDATE posts SET content = '$content', updated_at = NOW() WHERE id = $id";
        if (mysqli_query($conn, $sql)) {
            $post = $this->get($id);
            return new PostUpdateResponse('success', $post ? $post->post : null, 'Post updated successfully.');
        }
        return null;
    }

    public function delete($id): ?PostDeleteResponse
    {
        global $conn;
        $id = intval($id);
        $sql = "DELETE FROM posts WHERE id = $id";
        if (mysqli_query($conn, $sql)) {
            return new PostDeleteResponse('success', 'Post deleted successfully.');
        }
        return null;
    }

  
    public function list(PostListFilter $filter): PostListResponse
    {
        global $conn;
        $where = '';
        if ($filter->user_id !== null) {
            $user_id = intval($filter->user_id);
            $where = "WHERE p.user_id = $user_id";
        }

        $sort_by = in_array($filter->sort_by, PostListFilter::ALLOWED_SORT_FIELDS) ? $filter->sort_by : 'timestamp';
        $order = strtolower($filter->order) === 'asc' ? 'ASC' : 'DESC';
        $limit = $filter->limit !== null ? "LIMIT " . intval($filter->limit) : '';
        $offset = $filter->offset !== null ? "OFFSET " . intval($filter->offset) : '';

        $sql = "SELECT p.*, u.username, u.email, es.upvotes, es.downvotes, es.shares, es.comments
            FROM posts p
            JOIN users u ON p.user_id = u.id
            LEFT JOIN engagementstats es ON p.id = es.post_id
            $where
            ORDER BY p.$sort_by $order
            $limit $offset";

        $result = mysqli_query($conn, $sql);
        $posts = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $posts[] = $row;
        }
        $status = empty($posts) ? 'empty' : 'success';
        $message = empty($posts) ? 'No posts found.' : 'Posts fetched successfully.';
        return new PostListResponse($status, $posts, $message);
    }

}
