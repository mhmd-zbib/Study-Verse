<?php
require_once __DIR__ . '/../services/PostService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';

class PostController {
    private $service;
    public function __construct() {
        $this->service = new PostService();
    }

    public function create($user_id, $data) {
        $post = $this->service->create($user_id, $data);
        return new ApiResponse(ApiStatus::SUCCESS, 'Post created successfully.', $post);
    }

    public function get($id) {
        $post = $this->service->get($id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Post fetched successfully.', $post);
    }

    public function update($id, $data) {
        $post = $this->service->update($id, $data);
        return new ApiResponse(ApiStatus::SUCCESS, 'Post updated successfully.', $post);
    }

    public function delete($id) {
         $this->service->delete($id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Post deleted successfully.');
    }

    public function list($filters = [], $current_user_id = null) {
        $filter = new PostListFilter($filters);
        $pageResponse = $this->service->list($filter, $current_user_id);
        return new ApiResponse(ApiStatus::SUCCESS, 'Posts fetched successfully.', $pageResponse);
    }
}
