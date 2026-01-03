<?php
class EngagementRequest {
    public $type;
    public $user_id;
    public $target_id;
    public function __construct($type, $user_id, $target_id) {
        $this->type = $type;
        $this->user_id = $user_id;
        $this->target_id = $target_id;
    }
}
