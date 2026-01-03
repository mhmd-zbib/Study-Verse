<?php
class FollowRequest {
    public $following_id;

    public function __construct($data) {
        $this->following_id = $data['following_id'] ?? null;
    }
}
