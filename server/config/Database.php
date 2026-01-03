<?php

// Hardcoded Aiven MySQL connection
$host = 'mysql-3dd1962c-hiresync.l.aivencloud.com';
$db   = 'defaultdb';
$user = 'avnadmin';
$pass = 'AVNS__G1BD5icSTEHFtyfezP';
$port = 10422;
$conn = mysqli_connect($host, $user, $pass, $db, $port);
if (!$conn) {
    http_response_code(500);
    $error = [
        'status' => 'error',
        'message' => 'Database connection failed',
        'error' => mysqli_connect_error(),
        'host' => $host,
        'db' => $db,
        'user' => $user,
        'port' => $port
    ];
    header('Content-Type: application/json');
    echo json_encode($error, JSON_PRETTY_PRINT);
    error_log('DB connection failed: ' . print_r($error, true));
    exit;
}
