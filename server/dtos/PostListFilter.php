<?php
class PostListFilter {
    public const ALLOWED_SORT_FIELDS = [
        'id', 'user_id', 'content', 'created_at', 'updated_at', 'timestamp'
    ];
    public ?int $user_id = null;
    public ?string $sort_by = 'created_at';
    public ?string $order = 'desc';
    public ?int $limit = null;
    public ?int $offset = null;

    public function __construct(array $data = []) {
        if (isset($data['user_id'])) $this->user_id = (int)$data['user_id'];
        if (isset($data['sort_by'])) $this->sort_by = $data['sort_by'];
        if (isset($data['order'])) $this->order = $data['order'];
        if (isset($data['limit'])) $this->limit = (int)$data['limit'];
        if (isset($data['offset'])) $this->offset = (int)$data['offset'];
    }
}
