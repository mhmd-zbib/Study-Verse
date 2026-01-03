<?php
require_once __DIR__ . '/../repositories/CommentRepository.php';
require_once __DIR__ . '/../dtos/CommentCreateRequest.php';
require_once __DIR__ . '/../dtos/CommentListResponse.php';

class CommentService {
    private $repo;
    public function __construct() {
        $this->repo = new CommentRepository();
    }

    public function create($post_id, $user_id, $data) {
        $content = $data['content'] ?? null;
        if (!$content) {
            return false;
        }
        return $this->repo->create($post_id, $user_id, $content);
    }

    public function list($post_id) {
        return $this->repo->list($post_id);
    }
}
