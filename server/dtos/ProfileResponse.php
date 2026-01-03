<?php
class ProfileResponse {
    public $status;
    public $profile;
    public $message;
    public function __construct($status, $profile = null, $message = '') {
        $this->status = $status;
        $this->profile = $profile;
        $this->message = $message;
    }
}
