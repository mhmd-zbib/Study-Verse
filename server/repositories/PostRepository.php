<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/PostCreateResponse.php';
require_once __DIR__ . '/../dtos/PostGetResponse.php';
require_once __DIR__ . '/../dtos/PostListResponse.php';
require_once __DIR__ . '/../dtos/PostUpdateResponse.php';
require_once __DIR__ . '/../dtos/PostDeleteResponse.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';
require_once __DIR__ . '/../utils/PaginationUtil.php';

class PostRepository
{
    public function create($user_id, $title, $content, $image, $type): ?PostCreateResponse
    {
        global $conn;
        $user_id = intval($user_id);
        $title = mysqli_real_escape_string($conn, $title);
        $content = mysqli_real_escape_string($conn, $content);
        $image = $image ? ("'" . mysqli_real_escape_string($conn, $image) . "'") : 'NULL';
        $type = mysqli_real_escape_string($conn, $type);
        $sql = "INSERT INTO posts (user_id, title, content, image, type, created_at, updated_at) VALUES ($user_id, '$title', '$content', $image, '$type', NOW(), NOW())";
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

    public function update($id, $title, $content, $image = null, $type = null): ?PostUpdateResponse
    {
        global $conn;
        $id = intval($id);
        $title = mysqli_real_escape_string($conn, $title);
        $content = mysqli_real_escape_string($conn, $content);
        $set = "title = '$title', content = '$content', updated_at = NOW()";
        if ($image !== null) {
            $img = $image ? ("'" . mysqli_real_escape_string($conn, $image) . "'") : 'NULL';
            $set .= ", image = $img";
        }
        if ($type !== null) {
            $type = mysqli_real_escape_string($conn, $type);
            $set .= ", type = '$type'";
        }
        $sql = "UPDATE posts SET $set WHERE id = $id";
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

  
    public function list(PostListFilter $filter, $current_user_id = null): array
    {
        global $conn;
        $where = '';
        if ($filter->user_id !== null) {
            $user_id = intval($filter->user_id);
            $where = "WHERE p.user_id = $user_id";
        }

        // Get total count using PaginationUtil
        $totalElements = PaginationUtil::getTotalCount($conn, 'posts p', $where);

        // Smart ordering: by upvotes desc, then created_at desc, unless user requested a specific sort
        $userSort = $filter->getSort();
        $order = $filter->getOrder();
        $limitClause = PaginationUtil::buildLimitClause($filter->page, $filter->size);
        
        // Build ordering with priority for followed users
        if ($userSort === 'created_at' && $order === 'DESC') {
            // Default: smart order with followed users first
            $orderBy = 'is_following DESC, es.upvotes DESC, p.created_at DESC';
        } else {
            $orderBy = "is_following DESC, p.$userSort $order";
        }

        // SQL-heavy: use subquery for stats and check if user follows the post author
        $followCheck = '';
        if ($current_user_id !== null) {
            $current_user_id = intval($current_user_id);
            $followCheck = "LEFT JOIN user_relationships ur ON ur.following_id = p.user_id AND ur.follower_id = $current_user_id";
        }
        
        $sql = "SELECT p.*, u.username, u.email,
                IFNULL(es.upvotes, 0) as upvotes,
                IFNULL(es.downvotes, 0) as downvotes,
                IFNULL(es.shares, 0) as shares,
                IFNULL(es.comments, 0) as comments,
                IF(ur.id IS NOT NULL, 1, 0) as is_following
            FROM posts p
            JOIN users u ON p.user_id = u.id
            LEFT JOIN (
                SELECT post_id, upvotes, downvotes, shares, comments
                FROM engagement_stats
            ) es ON p.id = es.post_id
            $followCheck
            $where
            ORDER BY $orderBy$limitClause";

        $result = mysqli_query($conn, $sql);
        $posts = [];
        while ($row = mysqli_fetch_assoc($result)) {
            $posts[] = $row;
        }
        
        $postListResponse = new PostListResponse($posts);
        
        return [
            'posts' => $postListResponse->toArray(),
            'totalElements' => $totalElements,
            'currentPage' => $filter->page,
            'pageSize' => $filter->size
        ];
    }

}
