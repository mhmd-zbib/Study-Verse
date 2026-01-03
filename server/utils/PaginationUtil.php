<?php
require_once __DIR__ . '/../dtos/PageResponse.php';

class PaginationUtil {
    
    /**
     * Calculate offset from page and size
     */
    public static function getOffset(int $page, int $size): int {
        return ($page - 1) * $size;
    }

    /**
     * Get total count from a table with optional WHERE clause
     */
    public static function getTotalCount($conn, string $table, string $whereClause = ''): int {
        $sql = "SELECT COUNT(*) as total FROM $table $whereClause";
        $result = mysqli_query($conn, $sql);
        return (int)mysqli_fetch_assoc($result)['total'];
    }

    /**
     * Build LIMIT and OFFSET clause
     */
    public static function buildLimitClause(int $page, int $size): string {
        $limit = intval($size);
        $offset = self::getOffset($page, $size);
        return " LIMIT $limit OFFSET $offset";
    }

    /**
     * Create a PageResponse from data
     */
    public static function createPageResponse(array $content, int $totalElements, int $currentPage, int $pageSize): PageResponse {
        return new PageResponse($content, $totalElements, $currentPage, $pageSize);
    }

    /**
     * Validate and sanitize pagination parameters
     */
    public static function validatePage(int $page): int {
        return max(1, $page);
    }

    public static function validateSize(int $size, int $maxSize = 100): int {
        return max(1, min($size, $maxSize));
    }
}
