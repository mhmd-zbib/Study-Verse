<?php
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class ErrorMiddleware {
    public static function handle($callback) {
        try {
            return $callback();
        } catch (ErrorHandler $e) {
            $code = $e->httpCode;
            http_response_code($code);
            $status = self::statusFromCode($code);
            $message = $e->getMessage() ?: self::defaultMessage($code);
            return new ApiResponse($status, $message, null);
        } catch (Exception $e) {
            http_response_code(500);
            return new ApiResponse(ApiStatus::ERROR, 'Internal server error', null);
        }
    }

    private static function statusFromCode($code) {
        if ($code >= 200 && $code < 300) return ApiStatus::SUCCESS;
        if ($code === 400) return ApiStatus::VALIDATION_ERROR;
        if ($code === 401) return ApiStatus::UNAUTHORIZED;
        if ($code === 403) return ApiStatus::FORBIDDEN;
        if ($code === 404) return ApiStatus::NOT_FOUND;
        if ($code === 422) return ApiStatus::VALIDATION_ERROR;
        if ($code >= 500) return ApiStatus::ERROR;
        return ApiStatus::ERROR;
    }

    private static function defaultMessage($code) {
        switch ($code) {
            case 400: return 'Bad request';
            case 401: return 'Unauthorized';
            case 403: return 'Forbidden';
            case 404: return 'Not found';
            case 422: return 'Unprocessable entity';
            case 500: return 'Internal server error';
            default: return 'An error occurred';
        }
    }
}
