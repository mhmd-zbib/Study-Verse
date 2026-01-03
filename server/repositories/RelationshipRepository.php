<?php
require_once __DIR__ . '/../config/Database.php';
require_once __DIR__ . '/../models/UserRelationship.php';
require_once __DIR__ . '/../dtos/FollowResponse.php';
require_once __DIR__ . '/../dtos/FollowersListResponse.php';
require_once __DIR__ . '/../dtos/FollowingListResponse.php';

class RelationshipRepository {
    
    // Follow a user
    public function follow($follower_id, $following_id) {
        global $conn;
        $follower_id = intval($follower_id);
        $following_id = intval($following_id);

        // Check if already following
        if ($this->isFollowing($follower_id, $following_id)) {
            throw new Exception('Already following this user.');
        }

        // Check if trying to follow self
        if ($follower_id === $following_id) {
            throw new Exception('Cannot follow yourself.');
        }

        $sql = "INSERT INTO user_relationships (follower_id, following_id, created_at) 
                VALUES ($follower_id, $following_id, NOW())";
        
        if (mysqli_query($conn, $sql)) {
            return new FollowResponse([
                'follower_id' => $follower_id,
                'following_id' => $following_id,
                'created_at' => date('Y-m-d H:i:s')
            ]);
        }
        
        throw new Exception('Failed to follow user.');
    }

    // Unfollow a user
    public function unfollow($follower_id, $following_id) {
        global $conn;
        $follower_id = intval($follower_id);
        $following_id = intval($following_id);

        $sql = "DELETE FROM user_relationships 
                WHERE follower_id = $follower_id AND following_id = $following_id";
        
        if (mysqli_query($conn, $sql)) {
            if (mysqli_affected_rows($conn) > 0) {
                return true;
            }
            throw new Exception('You are not following this user.');
        }
        
        throw new Exception('Failed to unfollow user.');
    }

    // Check if user is following another user
    public function isFollowing($follower_id, $following_id) {
        global $conn;
        $follower_id = intval($follower_id);
        $following_id = intval($following_id);

        $sql = "SELECT COUNT(*) as count FROM user_relationships 
                WHERE follower_id = $follower_id AND following_id = $following_id";
        
        $result = mysqli_query($conn, $sql);
        $row = mysqli_fetch_assoc($result);
        
        return $row['count'] > 0;
    }

    // Get followers of a user
    public function getFollowers($user_id) {
        global $conn;
        $user_id = intval($user_id);

        $sql = "SELECT u.id as user_id, u.username, u.email, ur.created_at as followed_at
                FROM user_relationships ur
                INNER JOIN users u ON ur.follower_id = u.id
                WHERE ur.following_id = $user_id
                ORDER BY ur.created_at DESC";
        
        $result = mysqli_query($conn, $sql);
        $followers = [];
        
        while ($row = mysqli_fetch_assoc($result)) {
            $followers[] = $row;
        }
        
        return new FollowersListResponse($followers);
    }

    // Get users that a user is following
    public function getFollowing($user_id) {
        global $conn;
        $user_id = intval($user_id);

        $sql = "SELECT u.id as user_id, u.username, u.email, ur.created_at as followed_at
                FROM user_relationships ur
                INNER JOIN users u ON ur.following_id = u.id
                WHERE ur.follower_id = $user_id
                ORDER BY ur.created_at DESC";
        
        $result = mysqli_query($conn, $sql);
        $following = [];
        
        while ($row = mysqli_fetch_assoc($result)) {
            $following[] = $row;
        }
        
        return new FollowingListResponse($following);
    }

    // Get follower and following counts
    public function getCounts($user_id) {
        global $conn;
        $user_id = intval($user_id);

        $sql = "SELECT 
                    (SELECT COUNT(*) FROM user_relationships WHERE following_id = $user_id) as followers_count,
                    (SELECT COUNT(*) FROM user_relationships WHERE follower_id = $user_id) as following_count";
        
        $result = mysqli_query($conn, $sql);
        return mysqli_fetch_assoc($result);
    }
}
