<?php
require_once __DIR__ . '/../repositories/EngagementRepository.php';
require_once __DIR__ . '/../dtos/EngagementRequest.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class EngagementService {
    private $repo;
    public function __construct() {
        $this->repo = new EngagementRepository();
    }

    public function engage($targetId, $user_id, $data) {
        $type = $data['type'] ?? null;
        if (!$type) {
            return new ApiResponse(ApiStatus::ERROR, 'Engagement type required.');
        }
        switch ($type) {
            case 'upvote':
                return $this->repo->upvote($targetId, $user_id);
            case 'downvote':
                return $this->repo->downvote($targetId, $user_id);
            // Add more engagement types as needed
            default:
                return new ApiResponse(ApiStatus::ERROR, 'Unknown engagement type.');
        }
    }

    public function listVoters($post_id, $type = null) {
        return $this->repo->listVoters($post_id, $type);
    }
}
