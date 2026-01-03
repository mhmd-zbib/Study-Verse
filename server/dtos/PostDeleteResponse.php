<?php
class PostDeleteResponse {
    public $status;
    public $message;
    public function __construct($status, $message = '') {
        $this->status = $status;
        $this->message = $message;
    }
}
