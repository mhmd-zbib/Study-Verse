<?php
require_once __DIR__ . '/../services/RelationshipService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class RelationshipController {
    private $service;

    public function __construct() {
        $this->service = new RelationshipService();
    }

    public function follow($follower_id, $following_id) {
        try {
            $result = $this->service->follow($follower_id, $following_id);
            return new ApiResponse(ApiStatus::SUCCESS, 'Successfully followed user.', $result);
        } catch (Exception $e) {
            return new ApiResponse(ApiStatus::ERROR, $e->getMessage(), null);
        }
    }

    public function unfollow($follower_id, $following_id) {
        try {
            $this->service->unfollow($follower_id, $following_id);
            return new ApiResponse(ApiStatus::SUCCESS, 'Successfully unfollowed user.', null);
        } catch (Exception $e) {
            return new ApiResponse(ApiStatus::ERROR, $e->getMessage(), null);
        }
    }

    public function checkFollowing($follower_id, $following_id) {
        $isFollowing = $this->service->isFollowing($follower_id, $following_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Follow status retrieved.', [
            'is_following' => $isFollowing
        ]);
    }

    public function getFollowers($user_id) {
        $followers = $this->service->getFollowers($user_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Followers retrieved successfully.', $followers->toArray());
    }

    public function getFollowing($user_id) {
        $following = $this->service->getFollowing($user_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Following list retrieved successfully.', $following->toArray());
    }

    public function getCounts($user_id) {
        $counts = $this->service->getCounts($user_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Follow counts retrieved successfully.', $counts);
    }
}
