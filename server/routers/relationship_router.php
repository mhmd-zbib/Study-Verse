<?php
require_once __DIR__ . '/../controllers/RelationshipController.php';
require_once __DIR__ . '/../middleware/AuthMiddleware.php';

$relationshipController = $relationshipController ?? new RelationshipController();
$authMiddleware = new AuthMiddleware();

// Follow a user
register_route('POST', '/api/users/{id}/follow', function($params) use ($relationshipController, $authMiddleware) {
    $user = $authMiddleware->handle();
    $following_id = (int)$params['id'];
    $response = $relationshipController->follow($user->id, $following_id);
    http_response_code($response->status === 'success' ? 200 : 400);
    echo json_encode($response);
    exit;
});

// Unfollow a user
register_route('POST', '/api/users/{id}/unfollow', function($params) use ($relationshipController, $authMiddleware) {
    $user = $authMiddleware->handle();
    $following_id = (int)$params['id'];
    $response = $relationshipController->unfollow($user->id, $following_id);
    http_response_code($response->status === 'success' ? 200 : 400);
    echo json_encode($response);
    exit;
});

// Check if following a user
register_route('GET', '/api/users/{id}/following', function($params) use ($relationshipController, $authMiddleware) {
    $user = $authMiddleware->handle();
    $following_id = (int)$params['id'];
    $response = $relationshipController->checkFollowing($user->id, $following_id);
    http_response_code($response->status === 'success' ? 200 : 400);
    echo json_encode($response);
    exit;
});

// Get followers of a user
register_route('GET', '/api/users/{id}/followers', function($params) use ($relationshipController) {
    $user_id = (int)$params['id'];
    $response = $relationshipController->getFollowers($user_id);
    http_response_code($response->status === 'success' ? 200 : 404);
    echo json_encode($response);
    exit;
});

// Get users that a user is following
register_route('GET', '/api/users/{id}/followings', function($params) use ($relationshipController) {
    $user_id = (int)$params['id'];
    $response = $relationshipController->getFollowing($user_id);
    http_response_code($response->status === 'success' ? 200 : 404);
    echo json_encode($response);
    exit;
});

// Get follower and following counts
register_route('GET', '/api/users/{id}/follow-counts', function($params) use ($relationshipController) {
    $user_id = (int)$params['id'];
    $response = $relationshipController->getCounts($user_id);
    http_response_code($response->status === 'success' ? 200 : 404);
    echo json_encode($response);
    exit;
});
