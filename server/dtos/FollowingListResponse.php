<?php
class FollowingListResponse {
    private $following;

    public function __construct($following = []) {
        $this->following = array_map(function($user) {
            return [
                'user_id' => (int)$user['user_id'],
                'username' => $user['username'],
                'email' => $user['email'],
                'followed_at' => $user['followed_at']
            ];
        }, $following);
    }

    public function toArray() {
        return $this->following;
    }
}
