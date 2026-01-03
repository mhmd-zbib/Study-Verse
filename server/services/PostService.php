<?php
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../repositories/PostRepository.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';

class PostService {
    private $repo;
    public function __construct() {
        $this->repo = new PostRepository();
    }

    public function create($data) {
        $post_id = $this->repo->create($data['user_id'], $data['content']);
        if ($post_id === null) {
            throw new ErrorHandler('Failed to create post.', 500);
        }
        $post = $this->repo->get($post_id);
        if ($post === null) {
            throw new ErrorHandler('Failed to fetch created post.', 500);
        }
        return $post;
    }

    public function get($id) {
        $post = $this->repo->get($id);
        if ($post === null) {
            throw new ErrorHandler('Post not found.', 404);
        }
        return $post;
    }

    public function update($id, $data) {
        $post = $this->repo->update($id, $data['content']);
        if ($post === null) {
            throw new ErrorHandler('Failed to update post.', 500);
        }
        return $post;
    }

    public function delete($id) {
        $success = $this->repo->delete($id);
        if ($success === false) {
            throw new ErrorHandler('Failed to delete post.', 500);
        }
    }

    public function list(PostListFilter $filter) {
        $posts = $this->repo->list($filter);
        // if ($posts === null) {
        //     return [];
        // }
        return $posts;
    }
}

