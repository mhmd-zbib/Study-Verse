<?php
require_once __DIR__ . '/../services/UserService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class UserController {
    private $service;
    public function __construct() {
        $this->service = new UserService();
    }

    public function signup($data) {
        $user = $this->service->signup($data);
        $status = $user ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = $user ? 'User registered successfully.' : 'Signup failed.';
        return new ApiResponse($status, $message, $user);
    }

    public function login($data) {
        $user = $this->service->login($data);
        $status = $user ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = $user ? 'Login successful.' : 'Login failed.';
        return new ApiResponse($status, $message, $user);
    }

    public function getProfile($userId) {
        $profile = $this->service->getProfile($userId);
        $status = $profile ? ApiStatus::SUCCESS : ApiStatus::NOT_FOUND;
        $message = $profile ? 'Profile fetched successfully.' : 'Profile not found.';
        return new ApiResponse($status, $message, $profile);
    }

    public function test () {
        return new ApiResponse(ApiStatus::SUCCESS, 'User controller is working.');
    }

}
