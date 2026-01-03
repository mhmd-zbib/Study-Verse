<?php
require_once __DIR__ . '/../repositories/UserRepository.php';
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../dtos/UserLoginResponse.php';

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
        $token = bin2hex(random_bytes(32));
        $this->repo->setToken($user->id, $token);
        $user->token = $token;
        return $user;
    }

    public function login($data) {
        $userRow = $this->repo->findByEmailWithPassword($data['email']);
        if ($userRow === null) {
            throw new ErrorHandler('Invalid email or password.', 401);
        }
        
        if (!password_verify($data['password'], $userRow['password_hash'])) {
            throw new ErrorHandler('Invalid email or password.', 401);
        }
        
        $token = bin2hex(random_bytes(32));
        $this->repo->setToken($userRow['id'], $token);
        
        // Create response DTO
        $userRow['token'] = $token;
        return new UserLoginResponse($userRow);
    }

    public function getProfile($userId) {
        $profile = $this->repo->getProfile($userId);
        if ($profile === null) {
            throw new ErrorHandler('Profile not found.', 404);
        }
        return $profile;
    }
}
