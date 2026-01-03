<?php
class FollowersListResponse {
    private $followers;

    public function __construct($followers = []) {
        $this->followers = array_map(function($follower) {
            return [
                'user_id' => (int)$follower['user_id'],
                'username' => $follower['username'],
                'email' => $follower['email'],
                'followed_at' => $follower['followed_at']
            ];
        }, $followers);
    }

    public function toArray() {
        return $this->followers;
    }
}
