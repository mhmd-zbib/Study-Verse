<?php
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../repositories/PostRepository.php';

class PostService {
    private $repo;
    public function __construct() {
        $this->repo = new PostRepository();
    }

    public function create($data) {
        $post_id = $this->repo->create($data['user_id'], $data['content']);
        if ($post_id) {
            return $this->repo->get($post_id);
        }
        throw new ErrorHandler('Failed to create post.', 500);
    }

    public function get($id) {
        $post = $this->repo->get($id);
        if ($post) {
            return $post;
        }
        throw new ErrorHandler('Post not found.', 404);
    }

    public function update($id, $data) {
        $success = $this->repo->update($id, $data['content']);
        if ($success) {
            return $this->repo->get($id);
        }
        throw new ErrorHandler('Failed to update post.', 500);
    }

    public function delete($id) {
        $success = $this->repo->delete($id);
        if ($success) {
            return true;
        }
        throw new ErrorHandler('Failed to delete post.', 500);
    }

    public function list($filters = []) {
        $user_id = isset($filters['user_id']) ? $filters['user_id'] : null;
        $posts = $this->repo->list($user_id);
        if (is_array($posts)) {
            return $posts;
        }
        throw new ErrorHandler('Failed to fetch posts.', 500);
    }
}

