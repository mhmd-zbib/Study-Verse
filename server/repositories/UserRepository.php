<?php
require_once __DIR__ . '/../config.php';

class UserRepository {
    public function create($username, $email, $password) {
        global $conn;
        $username = mysqli_real_escape_string($conn, $username);
        $email = mysqli_real_escape_string($conn, $email);
        $password = password_hash($password, PASSWORD_BCRYPT);
        $sql = "INSERT INTO users (username, email, password_hash, created_at) VALUES ('$username', '$email', '$password', NOW())";
        if (mysqli_query($conn, $sql)) {
            return [
                'id' => mysqli_insert_id($conn),
                'username' => $username,
                'email' => $email
            ];
        }
        return null;
    }

    public function findByEmail($email) {
        global $conn;
        $email = mysqli_real_escape_string($conn, $email);
        $sql = "SELECT * FROM users WHERE email = '$email'";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return $row;
        }
        return null;
    }

    public function getProfile($userId) {
        global $conn;
        $userId = intval($userId);
        $sql = "SELECT u.id, u.username, u.email, p.bio, p.avatar_url FROM users u LEFT JOIN profile p ON u.id = p.user_id WHERE u.id = $userId";
        $result = mysqli_query($conn, $sql);
        if ($row = mysqli_fetch_assoc($result)) {
            return $row;
        }
        return null;
    }
}
