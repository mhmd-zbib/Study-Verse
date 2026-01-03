<?php
class CommentCreateRequest {
    public $user_id;
    public $content;
    public function __construct($user_id, $content) {
        $this->user_id = $user_id;
        $this->content = $content;
    }
}
