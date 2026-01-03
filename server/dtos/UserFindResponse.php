<?php
class UserFindResponse {
    public $id;
    public $username;
    public $email;

    public function __construct($data) {
        $this->id = $data['id'];
        $this->username = $data['username'];
        $this->email = $data['email'];
    }
}
