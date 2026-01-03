# API Documentation

This document provides a comprehensive overview of all available APIs in the system.

---

## Authentication APIs

### 1. User Signup
- **Method:** `POST`
- **Endpoint:** `/api/signup`
- **Authentication:** Not required
- **Description:** Register a new user account
- **Request Body:**
```json
{
  "username": "string",
  "email": "string",
  "password": "string"
}
```
- **Response (201 Created):**
```json
{
  "status": "success",
  "message": "User created successfully.",
  "data": {
    "id": 1,
    "username": "string",
    "email": "string",
    "created_at": "2026-01-03 12:34:56"
  }
}
```

### 2. User Login
- **Method:** `POST`
- **Endpoint:** `/api/login`
- **Authentication:** Not required
- **Description:** Authenticate user and receive access token
- **Request Body:**
```json
{
  "email": "string",
  "password": "string"
}
```
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Login successful.",
  "data": {
    "user": {
      "id": 1,
      "username": "string",
      "email": "string"
    },
    "token": "jwt_token_here"
  }
}
```

---

## User APIs

### 3. Get User Profile
- **Method:** `GET`
- **Endpoint:** `/api/users/{id}/profile`
- **Authentication:** Not required
- **Description:** Retrieve user profile information by user ID, including follower/following counts
- **URL Parameters:**
  - `id` (integer) - User ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Profile fetched successfully.",
  "data": {
    "id": 1,
    "username": "string",
    "email": "string",
    "bio": "string (optional)",
    "avatar_url": "string (optional)",
    "followers_count": 50,
    "following_count": 30
  }
}
```

### 4. Test Endpoint
- **Method:** `GET`
- **Endpoint:** `/api/test`
- **Authentication:** Not required
- **Description:** Test endpoint to verify API is working
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "API is working correctly.",
  "data": null
}
```

---

## Post APIs

### 5. Create Post
- **Method:** `POST`
- **Endpoint:** `/api/posts`
- **Authentication:** Required (Bearer Token)
- **Description:** Create a new post
- **Headers:**
  - `Authorization: Bearer {token}`
  - `Content-Type: application/json`
- **Request Body:**
```json
{
  "title": "string (optional)",
  "content": "string",
  "image": "string (optional, URL)",
  "type": "string (e.g., 'text', 'image', etc.)"
}
```
- **Response (201 Created):**
```json
{
  "status": "success",
  "message": "Post created successfully.",
  "data": {
    "id": 1,
    "user_id": 1,
    "title": "string",
    "content": "string",
    "image": "string",
    "type": "text",
    "created_at": "2026-01-03 12:34:56",
    "updated_at": "2026-01-03 12:34:56",
    "username": "string",
    "email": "string",
    "upvotes": 0,
    "downvotes": 0,
    "shares": 0,
    "comments": 0
  }
}
```

### 6. Get Post by ID
- **Method:** `GET`
- **Endpoint:** `/api/posts/{id}`
- **Authentication:** Required (Bearer Token)
- **Description:** Retrieve a specific post by ID
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Post fetched successfully.",
  "data": {
    "id": 1,
    "user_id": 1,
    "title": "string",
    "content": "string",
    "image": "string",
    "type": "text",
    "created_at": "2026-01-03 12:34:56",
    "updated_at": "2026-01-03 12:34:56",
    "username": "string",
    "email": "string",
    "upvotes": 0,
    "downvotes": 0,
    "shares": 0,
    "comments": 0
  }
}
```

### 7. Update Post
- **Method:** `PUT`
- **Endpoint:** `/api/posts/{id}`
- **Authentication:** Not required (should be added)
- **Description:** Update an existing post
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Request Body:**
```json
{
  "title": "string (optional)",
  "content": "string (optional)",
  "image": "string (optional)",
  "type": "string (optional)"
}
```
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Post updated successfully.",
  "data": {
    "id": 1,
    "user_id": 1,
    "title": "string",
    "content": "string",
    "image": "string",
    "type": "text",
    "created_at": "2026-01-03 12:34:56",
    "updated_at": "2026-01-03 14:00:00",
    "username": "string",
    "email": "string",
    "upvotes": 0,
    "downvotes": 0,
    "shares": 0,
    "comments": 0
  }
}
```

### 8. Delete Post
- **Method:** `DELETE`
- **Endpoint:** `/api/posts/{id}`
- **Authentication:** Not required (should be added)
- **Description:** Delete a post by ID
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Post deleted successfully.",
  "data": null
}
```

### 9. List Posts (Paginated)
- **Method:** `GET`
- **Endpoint:** `/api/posts`
- **Authentication:** Required (Bearer Token)
- **Description:** Retrieve a paginated list of posts with smart ordering (sorted by upvotes and recency)
- **Query Parameters:**
  - `page` (integer, optional, default: 0) - Page number
  - `size` (integer, optional, default: 10) - Number of items per page
  - `type` (string, optional) - Filter by post type
  - `user_id` (integer, optional) - Filter by user ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Posts fetched successfully.",
  "data": {
    "content": [
      {
        "id": 1,
        "user_id": 1,
        "title": "string",
        "content": "string",
        "image": "string",
        "type": "text",
        "created_at": "2026-01-03 12:34:56",
        "updated_at": "2026-01-03 12:34:56",
        "username": "string",
        "email": "string",
        "upvotes": 10,
        "downvotes": 2,
        "shares": 5,
        "comments": 3
      }
    ],
    "page": 0,
    "size": 10,
    "totalElements": 100,
    "totalPages": 10,
    "last": false
  }
}
```

---

## Comment APIs

### 10. Create Comment
- **Method:** `POST`
- **Endpoint:** `/api/posts/{id}/comments`
- **Authentication:** Required (Bearer Token)
- **Description:** Add a comment to a specific post
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Headers:**
  - `Authorization: Bearer {token}`
  - `Content-Type: application/json`
- **Request Body:**
```json
{
  "content": "string"
}
```
- **Response (201 Created):**
```json
{
  "status": "success",
  "message": "Comment created successfully.",
  "data": {
    "id": 1,
    "post_id": 1,
    "user_id": 1,
    "content": "string",
    "created_at": "2026-01-03 12:34:56"
  }
}
```

### 11. List Comments
- **Method:** `GET`
- **Endpoint:** `/api/posts/{id}/comments`
- **Authentication:** Not required
- **Description:** Retrieve all comments for a specific post
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Comments fetched successfully.",
  "data": [
    {
      "id": 1,
      "post_id": 1,
      "user_id": 1,
      "content": "string",
      "created_at": "2026-01-03 12:34:56"
    }
  ]
}
```

---

## Engagement APIs

### 12. Vote on Post (Upvote/Downvote)
- **Method:** `POST`
- **Endpoint:** `/api/posts/{id}/votes`
- **Authentication:** Required (Bearer Token)
- **Description:** Upvote or downvote a post. Can toggle or switch votes.
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Headers:**
  - `Authorization: Bearer {token}`
  - `Content-Type: application/json`
- **Request Body:**
```json
{
  "type": "upvote"
}
```
or
```json
{
  "type": "downvote"
}
```
- **Behavior:**
  - If user hasn't voted: creates new vote
  - If user voted same type: removes vote (toggle)
  - If user voted different type: switches vote
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Vote registered successfully.",
  "data": {
    "post_id": 1,
    "user_id": 1,
    "type": "upvote",
    "created_at": "2026-01-03 12:34:56"
  }
}
```

### 13. List Voters for Post
- **Method:** `GET`
- **Endpoint:** `/api/posts/{id}/votes`
- **Authentication:** Not required
- **Description:** Retrieve users who voted on a post with smart ordering (by timestamp and upvotes)
- **URL Parameters:**
  - `id` (integer) - Post ID
- **Query Parameters:**
  - `type` (string, optional) - Filter by vote type: `upvote` or `downvote`
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Voters fetched successfully.",
  "data": [
    {
      "user_id": 1,
      "username": "string",
      "email": "string",
      "vote_type": "upvote",
      "voted_at": "2026-01-03 12:34:56"
    }
  ]
}
```

---

## User Relationship APIs

### 14. Follow User
- **Method:** `POST`
- **Endpoint:** `/api/users/{id}/follow`
- **Authentication:** Required (Bearer Token)
- **Description:** Follow another user
- **URL Parameters:**
  - `id` (integer) - User ID to follow
- **Headers:**
  - `Authorization: Bearer {token}`
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Successfully followed user.",
  "data": {
    "follower_id": 1,
    "following_id": 2,
    "created_at": "2026-01-03 12:34:56"
  }
}
```
- **Error Response (400):**
```json
{
  "status": "error",
  "message": "Already following this user.",
  "data": null
}
```
or
```json
{
  "status": "error",
  "message": "Cannot follow yourself.",
  "data": null
}
```

### 15. Unfollow User
- **Method:** `POST`
- **Endpoint:** `/api/users/{id}/unfollow`
- **Authentication:** Required (Bearer Token)
- **Description:** Unfollow a user
- **URL Parameters:**
  - `id` (integer) - User ID to unfollow
- **Headers:**
  - `Authorization: Bearer {token}`
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Successfully unfollowed user.",
  "data": null
}
```
- **Error Response (400):**
```json
{
  "status": "error",
  "message": "You are not following this user.",
  "data": null
}
```

### 16. Check Following Status
- **Method:** `GET`
- **Endpoint:** `/api/users/{id}/following`
- **Authentication:** Required (Bearer Token)
- **Description:** Check if you are following a specific user
- **URL Parameters:**
  - `id` (integer) - User ID to check
- **Headers:**
  - `Authorization: Bearer {token}`
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Follow status retrieved.",
  "data": {
    "is_following": true
  }
}
```

### 17. Get User Followers
- **Method:** `GET`
- **Endpoint:** `/api/users/{id}/followers`
- **Authentication:** Not required
- **Description:** Get list of users who follow a specific user
- **URL Parameters:**
  - `id` (integer) - User ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Followers retrieved successfully.",
  "data": [
    {
      "user_id": 3,
      "username": "string",
      "email": "string",
      "followed_at": "2026-01-03 12:34:56"
    }
  ]
}
```

### 18. Get User Following List
- **Method:** `GET`
- **Endpoint:** `/api/users/{id}/followings`
- **Authentication:** Not required
- **Description:** Get list of users that a specific user is following
- **URL Parameters:**
  - `id` (integer) - User ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Following list retrieved successfully.",
  "data": [
    {
      "user_id": 5,
      "username": "string",
      "email": "string",
      "followed_at": "2026-01-03 12:34:56"
    }
  ]
}
```

### 19. Get Follow Counts
- **Method:** `GET`
- **Endpoint:** `/api/users/{id}/follow-counts`
- **Authentication:** Not required
- **Description:** Get the number of followers and following for a user
- **URL Parameters:**
  - `id` (integer) - User ID
- **Response (200 OK):**
```json
{
  "status": "success",
  "message": "Follow counts retrieved successfully.",
  "data": {
    "followers_count": 150,
    "following_count": 75
  }
}
```

---

## Response Format

All API responses follow this standard format:

```json
{
  "status": "success" | "error",
  "message": "Description of the result",
  "data": {} | [] | null
}
```

## Error Handling

When an error occurs, the API returns an appropriate HTTP status code and error message:

- **400 Bad Request:** Invalid input or missing required fields
- **401 Unauthorized:** Authentication required or invalid token
- **404 Not Found:** Resource not found
- **500 Internal Server Error:** Server-side error

Example error response:
```json
{
  "status": "error",
  "message": "Invalid credentials provided.",
  "data": null
}
```

## Authentication

Most endpoints require authentication using Bearer Token:

**Header Format:**
```
Authorization: Bearer {your_jwt_token}
```

To obtain a token, use the `/api/login` endpoint.

---

## Notes

1. **Pagination:** The post listing API uses Spring Boot-style pagination with `page` and `size` parameters
2. **Smart Ordering:** Posts are ordered using SQL algorithm prioritizing upvotes and recency
3. **Vote Toggle:** The voting system supports toggling (removing vote) and switching between upvote/downvote
4. **Image Support:** Posts now support optional title and image fields
5. **User Relationships:** Users can follow/unfollow each other; prevents self-following and duplicate follows
6. **Profile Counts:** User profiles automatically include follower and following counts

---

## API Summary

- **Authentication:** 2 endpoints (signup, login)
- **User Management:** 2 endpoints (profile, test)
- **User Relationships:** 6 endpoints (follow, unfollow, check status, followers list, following list, counts)
- **Posts:** 5 endpoints (create, get, update, delete, list)
- **Comments:** 2 endpoints (create, list)
- **Engagement:** 2 endpoints (vote, list voters)

**Total:** 19 API endpoints

---

*Last Updated: January 3, 2026*
