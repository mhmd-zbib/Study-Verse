<?php
require_once __DIR__ . '/../services/CommentService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class CommentController {
    private $service;
    public function __construct() {
        $this->service = new CommentService();
    }

    public function create($post_id, $user_id, $data) {
        $comment = $this->service->create($post_id, $user_id, $data);
        return new ApiResponse(ApiStatus::SUCCESS, 'Comment created successfully.', $comment);
    }

    public function list($post_id) {
        $comments = $this->service->list($post_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Comments fetched successfully.', $comments->comments);
    }
}
