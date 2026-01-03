<?php

class UserEngagement {
    public $id;
    public $user_id;
    public $post_id;
    // engagement_type: upvote, downvote, share, comment, etc.
    public $engagement_type;
    public $created_at;
    // Optionally, add a value or metadata field for extensibility
    public $meta;
}
