<?php
class UserCreateResponse {
    public $status;
    public $user;
    public $message;
    public function __construct($status, $user = null, $message = '') {
        $this->status = $status;
        $this->user = $user;
        $this->message = $message;
    }
}
