<?php
class ProfileRequest {
    public $userId;
    public function __construct($userId) {
        $this->userId = $userId;
    }
}
