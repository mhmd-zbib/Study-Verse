<?php
require_once __DIR__ . '/../controllers/CommentController.php';
require_once __DIR__ . '/../middleware/AuthMiddleware.php';

$commentController = $commentController ?? new CommentController();
$authMiddleware = new AuthMiddleware();

register_route('POST', '/api/posts/{id}/comments', function($params) use ($commentController, $authMiddleware) {
	$user = $authMiddleware->handle();
	$post_id = $params['id'];
	$data = json_decode(file_get_contents('php://input'), true);
	$response = $commentController->create($post_id, $user->id, $data);
	http_response_code($response->status === 'success' ? 201 : 400);
	echo json_encode($response);
    exit;
});

register_route('GET', '/api/posts/{id}/comments', function($params) use ($commentController) {
    $post_id = $params['id'];
    $response = $commentController->list($post_id);
    http_response_code($response->status === 'success' ? 200 : 404);
    echo json_encode($response);
    exit;
});
