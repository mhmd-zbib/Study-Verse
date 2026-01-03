<?php
require_once __DIR__ . '/Pageable.php';

class PostListFilter extends Pageable
{
    public const ALLOWED_SORT_FIELDS = [
        'id',
        'user_id',
        'content',
        'created_at',
        'updated_at',
        'timestamp'
    ];
    public ?int $user_id = null;

    public function __construct(array $data = [])
    {
        parent::__construct($data);
        if (isset($data['user_id']))
            $this->user_id = (int) $data['user_id'];
        
        // Validate sort field
        if (isset($data['sort_by']) && !in_array($data['sort_by'], self::ALLOWED_SORT_FIELDS)) {
            $this->sort_by = 'created_at';
        }
    }
}