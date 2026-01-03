<?php
class CommentCreateResponse {
    public $id;
    public $post_id;
    public $user_id;
    public $content;
    public $created_at;

    public function __construct($data) {
        $this->id = $data['id'];
        $this->post_id = $data['post_id'];
        $this->user_id = $data['user_id'];
        $this->content = $data['content'];
        $this->created_at = $data['created_at'];
    }
}
