<?php
require_once __DIR__ . '/../services/EngagementService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class EngagementController {
    private $service;
    public function __construct() {
        $this->service = new EngagementService();
    }

    public function engage($targetId, $user_id, $data) {
        $result = $this->service->engage($targetId, $user_id, $data);
        return new ApiResponse(ApiStatus::SUCCESS, 'Engagement recorded successfully.', $result);
    }

    public function listVoters($post_id, $type = null) {
        $result = $this->service->listVoters($post_id, $type);
        return new ApiResponse(ApiStatus::SUCCESS, 'Voters fetched successfully.', $result);
    }
}
