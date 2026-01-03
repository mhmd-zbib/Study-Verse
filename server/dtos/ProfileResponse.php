<?php
class ProfileResponse {
    public $id;
    public $username;
    public $email;
    public $bio;
    public $avatar_url;
    public $followers_count;
    public $following_count;

    public function __construct($data) {
        $this->id = $data['id'];
        $this->username = $data['username'];
        $this->email = $data['email'];
        $this->bio = $data['bio'] ?? null;
        $this->avatar_url = $data['avatar_url'] ?? null;
        $this->followers_count = (int)($data['followers_count'] ?? 0);
        $this->following_count = (int)($data['following_count'] ?? 0);
    }
}
