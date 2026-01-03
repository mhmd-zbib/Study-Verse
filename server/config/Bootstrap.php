<?php
require_once __DIR__ . '/../middleware/AuthMiddleware.php';
require_once __DIR__ . '/../controllers/PostController.php';
require_once __DIR__ . '/../controllers/UserController.php';
$auth = new AuthMiddleware();
$postController = new PostController();
$userController = new UserController();

// Load database connection
require_once __DIR__ . '/Database.php';

// Load routers
require_once __DIR__ . '/router.php';
require_once __DIR__ . '/../routers/user_router.php';
require_once __DIR__ . '/../routers/post_router.php';
require_once __DIR__ . '/../routers/engagement_router.php';
require_once __DIR__ . '/../routers/comment_router.php';
require_once __DIR__ . '/../routers/relationship_router.php';

// Centralized router function
function route_request($request_uri, $request_method, $userController, $postController) {
	// /api/signup
	if ($request_uri === '/api/signup' && $request_method === 'POST') {
		$data = json_decode(file_get_contents('php://input'), true);
		$response = $userController->signup($data);
		http_response_code($response->status === 'success' ? 201 : 400);
		echo json_encode($response);
		exit;
	}
	// /api/test
	if ($request_uri === '/api/test') {
		$response = $userController->test();
		http_response_code(200);
		echo json_encode($response);
		exit;
	}
	// /api/hello
	if ($request_uri === '/api/hello') {
		http_response_code(200);
		echo json_encode([
			'status' => 'success',
			'message' => 'Hello from PHP API!',
			'method' => $request_method
		]);
		exit;
	}
	// Add more routes here as needed
}
