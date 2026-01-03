<?php
require_once __DIR__ . '/../repositories/RelationshipRepository.php';

class RelationshipService {
    private $repo;

    public function __construct() {
        $this->repo = new RelationshipRepository();
    }

    public function follow($follower_id, $following_id) {
        return $this->repo->follow($follower_id, $following_id);
    }

    public function unfollow($follower_id, $following_id) {
        return $this->repo->unfollow($follower_id, $following_id);
    }

    public function isFollowing($follower_id, $following_id) {
        return $this->repo->isFollowing($follower_id, $following_id);
    }

    public function getFollowers($user_id) {
        return $this->repo->getFollowers($user_id);
    }

    public function getFollowing($user_id) {
        return $this->repo->getFollowing($user_id);
    }

    public function getCounts($user_id) {
        return $this->repo->getCounts($user_id);
    }
}
