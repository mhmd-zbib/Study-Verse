<?php
require_once __DIR__ . '/../controllers/UserController.php';

$userController = $userController ?? new UserController();

register_route('POST', '/api/signup', function() use ($userController) {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $response = $userController->signup($data);
        http_response_code($response->status === 'success' ? 201 : 400);
        echo json_encode($response);
    } catch (ErrorHandler $e) {
        error_log("Signup ErrorHandler: " . $e->getMessage());
        http_response_code($e->getCode());
        echo json_encode([
            'status' => 'error',
            'message' => $e->getMessage(),
            'data' => null
        ]);
    } catch (Exception $e) {
        error_log("Signup Exception: " . $e->getMessage());
        error_log("Stack trace: " . $e->getTraceAsString());
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Internal server error: ' . $e->getMessage(),
            'data' => null
        ]);
    }
    exit;
});

register_route('POST', '/api/login', function() use ($userController) {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $response = $userController->login($data);
        http_response_code($response->status === 'success' ? 200 : 401);
        echo json_encode($response);
    } catch (ErrorHandler $e) {
        http_response_code($e->getCode());
        echo json_encode([
            'status' => 'error',
            'message' => $e->getMessage(),
            'data' => null
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Internal server error',
            'data' => null
        ]);
    }
    exit;
});

register_route('GET', '/api/users/{id}/profile', function($params) use ($userController) {
    $userId = $params['id'];
    $response = $userController->getProfile($userId);
    http_response_code($response->status === 'success' ? 200 : 404);
    echo json_encode($response);
    exit;
});

register_route('GET', '/api/test', function() use ($userController) {
    $response = $userController->test();
    http_response_code($response->status === 'success' ? 200 : 500);
    echo json_encode($response);
    exit;
});
