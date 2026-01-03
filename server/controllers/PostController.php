<?php
require_once __DIR__ . '/../services/PostService.php';
require_once __DIR__ . '/../dtos/ApiResponse.php';
require_once __DIR__ . '/../dtos/ApiStatus.php';

class PostController {
    private $service;
    public function __construct() {
        $this->service = new PostService();
    }

    public function create($data) {
        $post = $this->service->create($data);
        $status = $post ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = $post ? 'Post created successfully.' : 'Failed to create post.';
        return new ApiResponse($status, $message, $post);
    }

    public function get($id) {
        $post = $this->service->get($id);
        $status = $post ? ApiStatus::SUCCESS : ApiStatus::NOT_FOUND;
        $message = $post ? 'Post fetched successfully.' : 'Post not found.';
        return new ApiResponse($status, $message, $post);
    }

    public function update($id, $data) {
        $post = $this->service->update($id, $data);
        $status = $post ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = $post ? 'Post updated successfully.' : 'Failed to update post.';
        return new ApiResponse($status, $message, $post);
    }

    public function delete($id) {
        $success = $this->service->delete($id);
        $status = $success ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = $success ? 'Post deleted successfully.' : 'Failed to delete post.';
        return new ApiResponse($status, $message);
    }

    public function list($filters = []) {
        $posts = $this->service->list($filters);
        $status = is_array($posts) ? ApiStatus::SUCCESS : ApiStatus::ERROR;
        $message = is_array($posts) ? 'Posts fetched successfully.' : 'Failed to fetch posts.';
        return new ApiResponse($status, $message, $posts);
    }
}
