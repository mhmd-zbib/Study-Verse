<?php
require_once __DIR__ . '/../controllers/EngagementController.php';
require_once __DIR__ . '/../middleware/AuthMiddleware.php';

$engagementController = $engagementController ?? new EngagementController();
$authMiddleware = new AuthMiddleware();

register_route('POST', '/api/posts/{id}/votes', function($params) use ($engagementController, $authMiddleware) {
	$user = $authMiddleware->handle();
	$id = $params['id'];
	$data = json_decode(file_get_contents('php://input'), true);
	$response = $engagementController->engage($id, $user->id, $data);
	http_response_code($response->status === 'success' ? 200 : 400);
	echo json_encode($response);
    exit;
});

// GET /api/posts/{id}/votes?type=upvote|downvote
register_route('GET', '/api/posts/{id}/votes', function($params) use ($engagementController) {
	$post_id = $params['id'];
	$type = isset($_GET['type']) ? $_GET['type'] : null;
	$response = $engagementController->listVoters($post_id, $type);
	http_response_code($response->status === 'success' ? 200 : 400);
	echo json_encode($response);
	exit;
});
