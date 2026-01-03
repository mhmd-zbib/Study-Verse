<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../dtos/ProfileResponse.php';
require_once __DIR__ . '/../dtos/UserCreateResponse.php';
require_once __DIR__ . '/../dtos/UserLoginResponse.php';
require_once __DIR__ . '/../dtos/UserFindResponse.php';

class UserRepository {
    public function findByToken($token): ?UserFindResponse {
        global $conn;
        $token = mysqli_real_escape_string($conn, $token);
        $sql = "SELECT * FROM users WHERE token = '$token'";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return new UserFindResponse($row);
        }
        return null;
    }
    public function setToken($userId, $token): bool {
        global $conn;
        $userId = intval($userId);
        $token = mysqli_real_escape_string($conn, $token);
        $sql = "UPDATE users SET token = '$token' WHERE id = $userId";
        return mysqli_query($conn, $sql) !== false;
    }
    
    public function create($username, $email, $password): ?UserCreateResponse {
        global $conn;
        $username = mysqli_real_escape_string($conn, $username);
        $email = mysqli_real_escape_string($conn, $email);
        $password = password_hash($password, PASSWORD_BCRYPT);
        $sql = "INSERT INTO users (username, email, password_hash, created_at) VALUES ('$username', '$email', '$password', NOW())";
        if (mysqli_query($conn, $sql)) {
            $user = [
                'id' => mysqli_insert_id($conn),
                'username' => $username,
                'email' => $email,
                'token' => null
            ];
            return new UserCreateResponse($user);
        }
        return null;
    }

    public function findByEmail($email): ?UserLoginResponse {
        global $conn;
        $email = mysqli_real_escape_string($conn, $email);
        $sql = "SELECT * FROM users WHERE email = '$email'";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return new UserLoginResponse($row);
        }
        return null;
    }

    public function findByEmailWithPassword($email): ?array {
        global $conn;
        $email = mysqli_real_escape_string($conn, $email);
        $sql = "SELECT * FROM users WHERE email = '$email'";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return $row;
        }
        return null;
    }

    public function getProfile($userId): ?ProfileResponse {
        global $conn;
        $userId = intval($userId);
        $sql = "SELECT 
                    u.id, 
                    u.username, 
                    u.email, 
                    p.bio, 
                    p.avatar_url,
                    (SELECT COUNT(*) FROM user_relationships WHERE following_id = u.id) as followers_count,
                    (SELECT COUNT(*) FROM user_relationships WHERE follower_id = u.id) as following_count
                FROM users u 
                LEFT JOIN profile p ON u.id = p.user_id 
                WHERE u.id = $userId";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return new ProfileResponse($row);
        }
        return null;
    }
}
