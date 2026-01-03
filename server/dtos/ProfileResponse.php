<?php
class ProfileResponse {
    public $id;
    public $username;
    public $email;
    public $bio;
    public $avatar_url;

    public function __construct($data) {
        $this->id = $data['id'];
        $this->username = $data['username'];
        $this->email = $data['email'];
        $this->bio = $data['bio'] ?? null;
        $this->avatar_url = $data['avatar_url'] ?? null;
    }
}
