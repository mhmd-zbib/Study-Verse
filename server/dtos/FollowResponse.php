<?php
class FollowResponse {
    public $follower_id;
    public $following_id;
    public $created_at;

    public function __construct($data) {
        $this->follower_id = (int)$data['follower_id'];
        $this->following_id = (int)$data['following_id'];
        $this->created_at = $data['created_at'];
    }
}
