<?php
require_once __DIR__ . '/../config/ErrorHandler.php';
require_once __DIR__ . '/../repositories/PostRepository.php';
require_once __DIR__ . '/../dtos/PostListFilter.php';

class PostService {
    private $repo;
    public function __construct() {
        $this->repo = new PostRepository();
    }

    public function create($user_id, $data) {
        if (!isset($data['type'])) {
            throw new ErrorHandler('Post type is required.', 400);
        }
        
        $allowedTypes = ['Computer Science', 'Mathematics', 'Physics', 'Chemistry', 'Biology', 'Engineering', 'Business', 'Psychology', 'History', 'Literature'];
        if (!in_array($data['type'], $allowedTypes)) {
            throw new ErrorHandler('Invalid post type.', 400);
        }
        
        $postResponse = $this->repo->create($user_id, $data['content'], $data['type']);
        if ($postResponse === null) {
            throw new ErrorHandler('Failed to create post.', 500);
        }
        return $postResponse;
    }

    public function get($id) {
        $post = $this->repo->get($id);
        if ($post === null) {
            throw new ErrorHandler('Post not found.', 404);
        }
        return $post;
    }

    public function update($id, $data) {
        $type = null;
        if (isset($data['type'])) {
            $allowedTypes = ['Computer Science', 'Mathematics', 'Physics', 'Chemistry', 'Biology', 'Engineering', 'Business', 'Psychology', 'History', 'Literature'];
            if (!in_array($data['type'], $allowedTypes)) {
                throw new ErrorHandler('Invalid post type.', 400);
            }
            $type = $data['type'];
        }
        
        $post = $this->repo->update($id, $data['content'], $type);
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

