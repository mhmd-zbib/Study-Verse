<?php
class Pageable {
    public int $page;
    public int $size;
    public ?string $sort_by;
    public ?string $order;

    public function __construct(array $data = []) {
        $this->page = isset($data['page']) ? max(1, (int)$data['page']) : 1;
        $this->size = isset($data['size']) ? max(1, min((int)$data['size'], 100)) : 10;
        $this->sort_by = $data['sort_by'] ?? null;
        $this->order = isset($data['order']) && strtolower($data['order']) === 'asc' ? 'asc' : 'desc';
    }

    public function getOffset(): int {
        return ($this->page - 1) * $this->size;
    }

    public function getLimit(): int {
        return $this->size;
    }

    public function getSort(): string {
        return $this->sort_by ?? 'created_at';
    }

    public function getOrder(): string {
        return strtoupper($this->order);
    }
}
