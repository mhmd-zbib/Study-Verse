<?php

// $host = 'mysql-3dd1962c-hiresync.l.aivencloud.com';
// $db   = 'defaultdb';
// $user = 'avnadmin';
// $pass = 'AVNS__G1BD5icSTEHFtyfezP';
// $port = 10422;


$host = '127.0.0.1';          // localhost or 127.0.0.1
$db   = 'studyverse';         // database you created in Docker
$user = 'root';               // root user
$pass = 'zbib';               // password you set when running the container
$port = 3306;                 // port mapped from Docker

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
