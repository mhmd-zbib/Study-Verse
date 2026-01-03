<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/PostCreateResponse.php';
require_once __DIR__ . '/../dtos/PostGetResponse.php';
require_once __DIR__ . '/../dtos/PostListResponse.php';
require_once __DIR__ . '/../dtos/PostUpdateResponse.php';
require_once __DIR__ . '/../dtos/PostDeleteResponse.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';

class PostRepository
{
    public function create($user_id, $content, $type): ?PostCreateResponse
    {
        global $conn;
        $user_id = intval($user_id);
        $content = mysqli_real_escape_string($conn, $content);
        $type = mysqli_real_escape_string($conn, $type);
        $sql = "INSERT INTO posts (user_id, content, type, created_at, updated_at) VALUES ($user_id, '$content', '$type', NOW(), NOW())";
        if (mysqli_query($conn, $sql)) {
            $post_id = mysqli_insert_id($conn);
            $post = $this->get($post_id);
            return $post ? new PostCreateResponse(get_object_vars($post)) : null;
        }
        return null;
    }

    public function get($id): ?PostGetResponse
    {
        global $conn;
        $id = intval($id);
        $sql = "SELECT p.*, u.username, u.email, COALESCE(es.upvotes, 0) as upvotes, COALESCE(es.downvotes, 0) as downvotes, COALESCE(es.shares, 0) as shares, COALESCE(es.comments, 0) as comments
                FROM posts p
                JOIN users u ON p.user_id = u.id
                LEFT JOIN engagement_stats es ON p.id = es.post_id
                WHERE p.id = $id";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return new PostGetResponse($row);
        }
        return null;
    }

    public function update($id, $content, $type = null): ?PostUpdateResponse
    {
        global $conn;
        $id = intval($id);
        $content = mysqli_real_escape_string($conn, $content);
        
        if ($type !== null) {
            $type = mysqli_real_escape_string($conn, $type);
            $sql = "UPDATE posts SET content = '$content', type = '$type', updated_at = NOW() WHERE id = $id";
        } else {
            $sql = "UPDATE posts SET content = '$content', updated_at = NOW() WHERE id = $id";
        }
        
        if (mysqli_query($conn, $sql)) {
            $post = $this->get($id);
            return $post ? new PostUpdateResponse(get_object_vars($post)) : null;
        }
        return null;
    }

    public function delete($id): ?PostDeleteResponse
    {
        global $conn;
        $id = intval($id);
        $sql = "DELETE FROM posts WHERE id = $id";
        if (mysqli_query($conn, $sql)) {
            return new PostDeleteResponse(true);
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

        $sort_by = in_array($filter->sort_by, PostListFilter::ALLOWED_SORT_FIELDS) ? $filter->sort_by : 'created_at';
        $order = strtolower($filter->order) === 'asc' ? 'ASC' : 'DESC';
        
        // Build LIMIT and OFFSET clause
        $limitClause = '';
        if ($filter->limit !== null) {
            $limitClause = " LIMIT " . intval($filter->limit);
            if ($filter->offset !== null) {
                $limitClause .= " OFFSET " . intval($filter->offset);
            }
        }

        $sql = "SELECT p.*, u.username, u.email, COALESCE(es.upvotes, 0) as upvotes, COALESCE(es.downvotes, 0) as downvotes, COALESCE(es.shares, 0) as shares, COALESCE(es.comments, 0) as comments
            FROM posts p
            JOIN users u ON p.user_id = u.id
            LEFT JOIN engagement_stats es ON p.id = es.post_id
            $where
            ORDER BY p.$sort_by $order$limitClause";

        $result = mysqli_query($conn, $sql);
        $posts = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $posts[] = $row;
        }
        return new PostListResponse($posts);
    }

}
