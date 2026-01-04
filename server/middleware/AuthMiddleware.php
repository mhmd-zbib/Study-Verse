<?php
require_once __DIR__ . '/../repositories/UserRepository.php';
require_once __DIR__ . '/../config/ErrorHandler.php';

class AuthMiddleware {
    private $repo;
    public function __construct() {
        $this->repo = new UserRepository();
    }

    public function handle() {
        // Get token from Authorization header
        $headers = getallheaders();
        
        // Check for Authorization header (case-insensitive)
        $authHeader = null;
        foreach ($headers as $key => $value) {
            if (strtolower($key) === 'authorization') {
                $authHeader = $value;
                break;
            }
        }
        
        if (!$authHeader) {
            throw new ErrorHandler('Authorization token missing.', 401);
        }
        
        $token = trim(str_replace('Bearer', '', $authHeader));
        
        if (!$token) {
            throw new ErrorHandler('Authorization token missing.', 401);
        }
        
        $user = $this->repo->findByToken($token);
        if ($user === null) {
            throw new ErrorHandler('Invalid or expired token.', 401);
        }
        return $user;
    }
}
