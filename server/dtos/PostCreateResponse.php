<?php
class PostCreateResponse {
    public $id;
    public $user_id;
    public $title;
    public $content;
    public $image;
    public $type;
    public $created_at;
    public $updated_at;
    public $username;
    public $email;
    public $upvotes;
    public $downvotes;
    public $shares;
    public $comments;

    public function __construct($data) {
        $this->id = (int)$data['id'];
        $this->user_id = (int)$data['user_id'];
        $this->title = $data['title'] ?? null;
        $this->content = $data['content'];
        $this->image = $data['image'] ?? null;
        $this->type = $data['type'];
        $this->created_at = $data['created_at'];
        $this->updated_at = $data['updated_at'];
        $this->username = $data['username'];
        $this->email = $data['email'];
        $this->upvotes = (int)($data['upvotes'] ?? 0);
        $this->downvotes = (int)($data['downvotes'] ?? 0);
        $this->shares = (int)($data['shares'] ?? 0);
        $this->comments = (int)($data['comments'] ?? 0);
    }
}
