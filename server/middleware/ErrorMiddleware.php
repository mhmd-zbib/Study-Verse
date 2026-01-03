<?php
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class ErrorMiddleware {
    public static function handle($callback) {
        try {
            return $callback();
        } catch (ErrorHandler $e) {
            http_response_code($e->httpCode);
            return new ApiResponse(ApiStatus::ERROR, $e->getMessage(), null);
        } catch (Exception $e) {
            http_response_code(500);
            return new ApiResponse(ApiStatus::ERROR, 'Internal server error', null);
        }
    }
}
