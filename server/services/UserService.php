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
        if ($user === null) {
            throw new ErrorHandler('Failed to register user.', 500);
        }
        return $user;
    }

    public function login($data) {
        $user = $this->repo->findByEmail($data['email']);
        if ($user === null || !password_verify($data['password'], $user->user['password_hash'])) {
            throw new ErrorHandler('Invalid email or password.', 401);
        }
        return $user;
    }

    public function getProfile($userId) {
        $profile = $this->repo->getProfile($userId);
        if ($profile === null) {
            throw new ErrorHandler('Profile not found.', 404);
        }
        return $profile;
    }
}
