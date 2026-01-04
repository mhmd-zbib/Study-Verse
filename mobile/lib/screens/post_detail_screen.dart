import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/comment_request.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import 'profile_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _apiService = ApiService();
  final _commentController = TextEditingController();
  
  Post? _post;
  List<Comment> _comments = [];
  bool _isLoadingPost = true;
  bool _isLoadingComments = true;
  bool _isSubmittingComment = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPost();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoadingComments = true);
    final response = await _apiService.getComments(widget.postId);
    if (response.isSuccess && response.data != null) {
      setState(() {
        _comments = List<Comment>.from(response.data as List);
        _isLoadingComments = false;
      });
    } else {
      setState(() {
        _comments = [];
        _isLoadingComments = false;
      });
    }
  }

  void _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;
    setState(() => _isSubmittingComment = true);
    final request = CommentRequest(content: _commentController.text.trim());
    final response = await _apiService.createComment(widget.postId, request);
    setState(() => _isSubmittingComment = false);
    if (mounted) {
      if (response.isSuccess) {
        _commentController.clear();
        _loadComments();
        _loadPost(); // Reload post to update comment count
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment added!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _vote(String type) async {
    // Implement voting logic here, e.g., call API and reload post
    // If not implemented, just reload post for now
    _loadPost();
  }

  void _sharePost() async {
    final url = '${AppConstants.baseUrl}${AppConstants.postsEndpoint}/${widget.postId}';
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Link copied to clipboard: $url'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() async {
    setState(() => _isLoadingPost = true);
    final response = await _apiService.getPost(widget.postId);
    if (response.isSuccess && response.data != null) {
      setState(() {
        _post = response.data;
        _isLoadingPost = false;
        _error = null;
      });
    } else {
      setState(() {
        _error = response.message;
        _isLoadingPost = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
      ),
      body: _isLoadingPost
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : _post == null
                  ? const Center(child: Text('Post not found'))
                  : ListView(
                      children: [
                        // Post content
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // User info
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProfileScreen(userId: _post!.userId),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      child: Text(_post!.username[0].toUpperCase()),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _post!.username,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                          Text(
                                            _post!.createdAt,
                                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Title
                              if (_post!.title != null && _post!.title!.isNotEmpty) ...[
                                Text(
                                  _post!.title!,
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                              ],
                              // Content
                              Text(_post!.content, style: const TextStyle(fontSize: 16)),
                              // Image
                              if (_post!.image != null && _post!.image!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _post!.image!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 100,
                                      color: Colors.grey[300],
                                      child: const Center(child: Icon(Icons.broken_image)),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              // Voting and stats
                              Row(
                                children: [
                                  _VoteButton(
                                    icon: Icons.arrow_upward,
                                    count: _post!.upvotes,
                                    color: Colors.deepOrange,
                                    onTap: () => _vote('upvote'),
                                  ),
                                  const SizedBox(width: 16),
                                  _VoteButton(
                                    icon: Icons.arrow_downward,
                                    count: _post!.downvotes,
                                    color: Colors.blue,
                                    onTap: () => _vote('downvote'),
                                  ),
                                  const SizedBox(width: 24),
                                  Icon(Icons.comment, size: 20, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${_post!.comments}',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(width: 16),
                                  GestureDetector(
                                    onTap: () => _sharePost(),
                                    child: Row(
                                      children: [
                                        Icon(Icons.share, size: 20, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${_post!.shares}',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 8, thickness: 8),
                        // Add comment section
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Add a comment',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _commentController,
                                      decoration: const InputDecoration(
                                        hintText: 'What are your thoughts?',
                                        border: OutlineInputBorder(),
                                      ),
                                      maxLines: 3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: _isSubmittingComment ? null : _submitComment,
                                  child: _isSubmittingComment
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Text('Comment'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 8, thickness: 8),
                        // Comments section
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Comments (${_comments.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _isLoadingComments
                                  ? const Center(child: CircularProgressIndicator())
                                  : _comments.isEmpty
                                      ? Center(
                                          child: Text(
                                            'No comments yet',
                                            style: TextStyle(color: Colors.grey[600]),
                                          ),
                                        )
                                      : Column(
                                          children: _comments.map((comment) {
                                            return Padding(
                                              padding: const EdgeInsets.only(bottom: 16),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => ProfileScreen(userId: comment.userId),
                                                            ),
                                                          );
                                                        },
                                                        child: Row(
                                                          children: [
                                                            CircleAvatar(
                                                              radius: 16,
                                                              child: Text(
                                                                (comment.username != null && comment.username!.isNotEmpty)
                                                                    ? comment.username![0].toUpperCase()
                                                                    : 'U',
                                                              ),
                                                            ),
                                                            const SizedBox(width: 8),
                                                            Text(
                                                              comment.username ?? 'User ${comment.userId}',
                                                              style: const TextStyle(
                                                                fontWeight: FontWeight.bold,
                                                                decoration: TextDecoration.underline,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        comment.createdAt,
                                                        style: TextStyle(
                                                          color: Colors.grey[600],
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(comment.content),
                                                  const Divider(),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _VoteButton({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
