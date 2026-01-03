<?php
require_once __DIR__ . '/../controllers/PostController.php';
require_once __DIR__ . '/../middleware/AuthMiddleware.php';

$postController = $postController ?? new PostController();
$authMiddleware = new AuthMiddleware();

register_route('POST', '/api/posts', function() use ($postController, $authMiddleware) {
	$user = $authMiddleware->handle();
	$data = json_decode(file_get_contents('php://input'), true);
	$response = $postController->create($user->id, $data);
	http_response_code($response->status === 'success' ? 201 : 400);
	echo json_encode($response);
	exit;
});

register_route('GET', '/api/posts/{id}', function($params) use ($postController, $authMiddleware) {
	$user = $authMiddleware->handle();
	$id = $params['id'];
	$response = $postController->get($id);
	http_response_code($response->status === 'success' ? 200 : 404);
	echo json_encode($response);
	exit;
});

register_route('PUT', '/api/posts/{id}', function($params) use ($postController) {
	$id = $params['id'];
	$data = json_decode(file_get_contents('php://input'), true);
	$response = $postController->update($id, $data);
	http_response_code($response->status === 'success' ? 200 : 400);
	echo json_encode($response);
	exit;
});

register_route('DELETE', '/api/posts/{id}', function($params) use ($postController) {
	$id = $params['id'];
	$response = $postController->delete($id);
	http_response_code($response->status === 'success' ? 200 : 404);
	echo json_encode($response);
	exit;
});

register_route('GET', '/api/posts', function() use ($postController, $authMiddleware) {
	$user = $authMiddleware->handle();
	$filters = $_GET;
	$response = $postController->list($filters, $user->id);
	http_response_code($response->status === 'success' ? 200 : 404);
	echo json_encode($response);
	exit;
});
