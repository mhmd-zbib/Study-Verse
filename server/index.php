<?php

// Enable CORS for Flutter app
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Content-Type: application/json');

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . '/config/Bootstrap.php';
require_once __DIR__ . '/config/router.php';

$request_uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$request_method = $_SERVER['REQUEST_METHOD'];

if ($request_uri === '/' || $request_uri === '') {
    http_response_code(200);
    echo json_encode([
        'status' => 'success',
        'message' => 'PHP Server is running!',
        'timestamp' => date('Y-m-d H:i:s')
    ]);
    exit;
}


dispatch_route($request_uri, $request_method);

http_response_code(404);
echo json_encode([
    'status' => 'error',
    'message' => 'Endpoint not found'
]);
