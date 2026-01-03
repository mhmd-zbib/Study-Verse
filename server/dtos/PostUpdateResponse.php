<?php
class PostUpdateResponse {
    public $status;
    public $post;
    public $message;
    public function __construct($status, $post = null, $message = '') {
        $this->status = $status;
        $this->post = $post;
        $this->message = $message;
    }
}
