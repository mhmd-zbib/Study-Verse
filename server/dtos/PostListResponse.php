<?php
class PostListResponse {
    private $posts;

    public function __construct($posts = []) {
        $this->posts = array_map(function($post) {
            return [
                'id' => (int)$post['id'],
                'user_id' => (int)$post['user_id'],
                'title' => $post['title'] ?? null,
                'content' => $post['content'],
                'image' => $post['image'] ?? null,
                'type' => $post['type'],
                'created_at' => $post['created_at'],
                'updated_at' => $post['updated_at'],
                'username' => $post['username'],
                'email' => $post['email'],
                'upvotes' => (int)($post['upvotes'] ?? 0),
                'downvotes' => (int)($post['downvotes'] ?? 0),
                'shares' => (int)($post['shares'] ?? 0),
                'comments' => (int)($post['comments'] ?? 0)
            ];
        }, $posts);
    }

    public function toArray() {
        return $this->posts;
    }
}
