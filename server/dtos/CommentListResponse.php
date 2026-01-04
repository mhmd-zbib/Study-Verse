<?php
class CommentListResponse {
    public $comments;

    public function __construct($comments = []) {
        $this->comments = array_map(function($comment) {
            return [
                'id' => $comment['id'],
                'post_id' => $comment['post_id'],
                'user_id' => $comment['user_id'],
                'content' => $comment['content'],
                'created_at' => $comment['created_at'],
                'username' => $comment['username'] ?? null,
                'email' => $comment['email'] ?? null
            ];
        }, $comments);
    }
}
