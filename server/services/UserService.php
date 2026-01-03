<?php
require_once __DIR__ . '/../repositories/UserRepository.php';
require_once __DIR__ . '/../config/ErrorHandler.php';

class UserService {
    private $repo;
    public function __construct() {
        $this->repo = new UserRepository();
    }

    public function signup($data) {
        $user = $this->repo->create($data['username'], $data['email'], $data['password']);
        if ($user) {
            return $user;
        }
        throw new ErrorHandler('Failed to register user.', 500);
    }

    public function login($data) {
        $user = $this->repo->findByEmail($data['email']);
        if ($user && password_verify($data['password'], $user['password_hash'])) {
            return $user;
        }
        throw new ErrorHandler('Invalid email or password.', 401);
    }

    public function getProfile($userId) {
        $profile = $this->repo->getProfile($userId);
        if ($profile) {
            return $profile;
        }
        throw new ErrorHandler('Profile not found.', 404);
    }
}
