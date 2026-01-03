<?php
class UserCreateResponse {
    public $id;
    public $username;
    public $email;
    public $token;

    public function __construct($data) {
        $this->id = $data['id'];
        $this->username = $data['username'];
        $this->email = $data['email'];
        $this->token = $data['token'] ?? null;
    }
}
