<?php
class UserRelationship {
    public $id;
    public $follower_id;
    public $following_id;
    public $created_at;

    public function __construct($data) {
        $this->id = $data['id'] ?? null;
        $this->follower_id = $data['follower_id'];
        $this->following_id = $data['following_id'];
        $this->created_at = $data['created_at'] ?? null;
    }
}
