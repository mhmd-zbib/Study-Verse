<?php
// Run this script once to set up the database
// Usage: php setup.php

require_once __DIR__ . '/config/Database.php';
global $conn;

echo "=== Starting Database Setup ===\n";

// Drop tables in reverse order to respect foreign key constraints
echo "Dropping existing tables...\n";
mysqli_query($conn, "SET FOREIGN_KEY_CHECKS = 0");
mysqli_query($conn, "DROP TABLE IF EXISTS url_shortener");
mysqli_query($conn, "DROP TABLE IF EXISTS user_engagement");
mysqli_query($conn, "DROP TABLE IF EXISTS engagement_stats");
mysqli_query($conn, "DROP TABLE IF EXISTS comments");
mysqli_query($conn, "DROP TABLE IF EXISTS posts");
mysqli_query($conn, "DROP TABLE IF EXISTS user_relationships");
mysqli_query($conn, "DROP TABLE IF EXISTS profile");
mysqli_query($conn, "DROP TABLE IF EXISTS users");
mysqli_query($conn, "SET FOREIGN_KEY_CHECKS = 1");
echo "Tables dropped successfully\n";

echo "Creating users table...\n";
$createUsersTable = "
CREATE TABLE IF NOT EXISTS users (
	id INT AUTO_INCREMENT PRIMARY KEY,
	username VARCHAR(255) NOT NULL,
	email VARCHAR(255) NOT NULL UNIQUE,
	password_hash VARCHAR(255) NOT NULL,
	token VARCHAR(255) DEFAULT NULL,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);";
mysqli_query($conn, $createUsersTable);
echo "Users table created\n";

echo "Creating profile table...\n";
$createProfilesTable = "
CREATE TABLE IF NOT EXISTS profile (
	id INT AUTO_INCREMENT PRIMARY KEY,
	user_id INT NOT NULL,
	bio TEXT,
	avatar_url VARCHAR(512),
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createProfilesTable);
echo "Profile table created\n";

echo "Creating posts table...\n";
echo "Posts table created\n";
$createPostsTable = "
CREATE TABLE IF NOT EXISTS posts (
	id INT AUTO_INCREMENT PRIMARY KEY,
	user_id INT NOT NULL,
	title VARCHAR(255) NOT NULL,
	content TEXT NOT NULL,
	image VARCHAR(512) DEFAULT NULL,
	type ENUM('Computer Science', 'Mathematics', 'Physics', 'Chemistry', 'Biology', 'Engineering', 'Business', 'Psychology', 'History', 'Literature') NOT NULL,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	updated_at TIMESTAMP NULL,
	FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createPostsTable);
echo "Posts table created\n";

echo "Creating comments table...\n";
$createCommentsTable = "
CREATE TABLE IF NOT EXISTS comments (
	id INT AUTO_INCREMENT PRIMARY KEY,
	post_id INT NOT NULL,
	user_id INT NOT NULL,
	content TEXT NOT NULL,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
	FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createCommentsTable);
echo "Comments table created\n";

echo "Creating engagement_stats table...\n";
$createEngagementStatsTable = "
CREATE TABLE IF NOT EXISTS engagement_stats (
	id INT AUTO_INCREMENT PRIMARY KEY,
	post_id INT NOT NULL UNIQUE,
	upvotes INT DEFAULT 0,
	downvotes INT DEFAULT 0,
	shares INT DEFAULT 0,
	comments INT DEFAULT 0,
	FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createEngagementStatsTable);
echo "Engagement_stats table created\n";

echo "Creating user_engagement table...\n";
echo "User_engagement table created\n";

$createUserEngagementTable = "
CREATE TABLE IF NOT EXISTS user_engagement (
	id INT AUTO_INCREMENT PRIMARY KEY,
	user_id INT NOT NULL,
	post_id INT NOT NULL,
	type ENUM('upvote', 'downvote', 'share', 'comment') NOT NULL,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
	FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createUserEngagementTable);
echo "User_engagement table created\n";

echo "Creating url_shortener table...\n";
$createUrlShortenerTable = "
CREATE TABLE IF NOT EXISTS url_shortener (
	id INT AUTO_INCREMENT PRIMARY KEY,
	user_id INT NOT NULL,
	original_url VARCHAR(1024) NOT NULL,
	short_code VARCHAR(16) NOT NULL UNIQUE,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);";
mysqli_query($conn, $createUrlShortenerTable);
echo "Url_shortener table created\n";

echo "Creating user_relationships table...\n";
$createUserRelationshipsTable = "
CREATE TABLE IF NOT EXISTS user_relationships (
	id INT AUTO_INCREMENT PRIMARY KEY,
	follower_id INT NOT NULL,
	following_id INT NOT NULL,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (follower_id) REFERENCES users(id) ON DELETE CASCADE,
	FOREIGN KEY (following_id) REFERENCES users(id) ON DELETE CASCADE,
	UNIQUE KEY unique_follow (follower_id, following_id)
);";
mysqli_query($conn, $createUserRelationshipsTable);
echo "User_relationships table created\n";

echo "=== Database Setup Complete ===\n";
echo "You can now start your server with: php -S localhost:8080 -t /home/zbib/Development/uni/flutter/server/\n";
