<?php
class PostDeleteResponse {
    public $success;

    public function __construct($success = true) {
        $this->success = $success;
    }
}
