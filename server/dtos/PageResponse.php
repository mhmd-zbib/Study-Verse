<?php
class PageResponse {
    public $content;
    public $totalPages;
    public $totalElements;
    public $currentPage;
    public $pageSize;
    public $hasNext;
    public $hasPrevious;

    public function __construct($content, $totalElements, $currentPage, $pageSize) {
        $this->content = $content;
        $this->totalElements = $totalElements;
        $this->currentPage = $currentPage;
        $this->pageSize = $pageSize;
        $this->totalPages = $pageSize > 0 ? (int)ceil($totalElements / $pageSize) : 0;
        $this->hasNext = $currentPage < $this->totalPages;
        $this->hasPrevious = $currentPage > 1;
    }
}
