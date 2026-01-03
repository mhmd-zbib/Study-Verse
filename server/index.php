<?php
header('Content-Type: application/json');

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

if ($request_uri === '/api/hello') {
    http_response_code(200);
    echo json_encode([
        'status' => 'success',
        'message' => 'Hello from PHP API!',
        'method' => $request_method
    ]);
    exit;
}

http_response_code(404);
echo json_encode([
    'status' => 'error',
    'message' => 'Endpoint not found'
]);
