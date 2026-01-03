<?php
class PostListResponse {
    public $status;
    public $posts;
    public $message;
    public function __construct($status, $posts = [], $message = '') {
        $this->status = $status;
        $this->posts = $posts;
        $this->message = $message;
    }
}
