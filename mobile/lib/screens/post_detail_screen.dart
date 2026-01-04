/// Post detail screen.
/// Shows full post content with comments and voting.
library;

import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';
import '../../features/posts/models/post.dart';
import '../../features/posts/models/comment.dart';
import '../../features/posts/services/post_service.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/error_display.dart';
import '../../shared/widgets/vote_button.dart';
import '../../shared/utils/snackbar_util.dart';
import '../../shared/utils/clipboard_util.dart';
import 'profile_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _postService = PostService.instance;
  final _commentController = TextEditingController();

  Post? _post;
  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    _currentUserId = await LocalStorage.getUserId();
    await _loadPost();
  }

  Future<void> _loadPost() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final postResult = await _postService.getPost(widget.postId);
    final commentsResult = await _postService.getComments(widget.postId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (postResult.isSuccess && postResult.data != null) {
          _post = postResult.data;
          _comments = commentsResult.data ?? [];
        } else {
          _error = postResult.message;
        }
      });
    }
  }

  Future<void> _handleVote(bool isUpvote) async {
    if (_post == null) return;

    final result = isUpvote
        ? await _postService.upvotePost(_post!.id)
        : await _postService.downvotePost(_post!.id);

    if (result.isSuccess) {
      await _refreshPost();
    } else if (mounted) {
      SnackbarUtil.showError(context, result.message);
    }
  }

  Future<void> _refreshPost() async {
    final result = await _postService.getPost(widget.postId);
    if (result.isSuccess && result.data != null && mounted) {
      setState(() => _post = result.data);
    }
  }

  Future<void> _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSubmitting = true);

    final result = await _postService.addComment(widget.postId, content);

    setState(() => _isSubmitting = false);

    if (result.isSuccess) {
      _commentController.clear();
      await _loadComments();
      if (mounted) SnackbarUtil.showSuccess(context, 'Comment added');
    } else if (mounted) {
      SnackbarUtil.showError(context, result.message);
    }
  }

  Future<void> _loadComments() async {
    final result = await _postService.getComments(widget.postId);
    if (result.isSuccess && mounted) {
      setState(() => _comments = result.data ?? []);
    }
  }

  Future<void> _deletePost() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await _postService.deletePost(widget.postId);
    if (result.isSuccess && mounted) {
      SnackbarUtil.showSuccess(context, 'Post deleted');
      Navigator.pop(context);
    } else if (mounted) {
      SnackbarUtil.showError(context, result.message);
    }
  }

  void _sharePost() {
    final url = _postService.getShareUrl(widget.postId);
    ClipboardUtil.copyToClipboard(context, url, 'Post link copied!');
  }

  void _navigateToProfile(int userId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Post'),
      actions: [
        IconButton(icon: const Icon(Icons.share), onPressed: _sharePost),
        if (_post != null && _post!.userId == _currentUserId)
          IconButton(icon: const Icon(Icons.delete), onPressed: _deletePost),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingIndicator();
    if (_error != null) return ErrorDisplay(message: _error!, onRetry: _loadPost);
    if (_post == null) return const ErrorDisplay(message: 'Post not found');

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadPost,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPostContent(),
                  const Divider(height: 32),
                  _buildCommentsSection(),
                ],
              ),
            ),
          ),
        ),
        _buildCommentInput(),
      ],
    );
  }

  Widget _buildPostContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPostHeader(),
        if (_post!.hasTitle) ...[
          const SizedBox(height: 12),
          Text(
            _post!.title!,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 12),
        Text(_post!.content, style: const TextStyle(fontSize: 16)),
        if (_post!.hasImage) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              _post!.imageUrl!,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 150,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, size: 48),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _buildVotingRow(),
      ],
    );
  }

  Widget _buildPostHeader() {
    return GestureDetector(
      onTap: () => _navigateToProfile(_post!.userId),
      child: Row(
        children: [
          UserAvatar(username: _post!.username, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_post!.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(_post!.timeAgo, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVotingRow() {
    return Row(
      children: [
        VoteButton(
          icon: Icons.arrow_upward,
          count: _post!.upvotes,
          isActive: _post!.userVote == 1,
          activeColor: Colors.orange,
          onPressed: () => _handleVote(true),
        ),
        const SizedBox(width: 8),
        Text(
          _post!.score.toString(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        VoteButton(
          icon: Icons.arrow_downward,
          count: _post!.downvotes,
          isActive: _post!.userVote == -1,
          activeColor: Colors.blue,
          onPressed: () => _handleVote(false),
        ),
        const Spacer(),
        Icon(Icons.comment_outlined, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text('${_comments.length}', style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildCommentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comments (${_comments.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (_comments.isEmpty)
          Center(
            child: Text('No comments yet', style: TextStyle(color: Colors.grey[600])),
          )
        else
          ..._comments.map(_buildCommentCard),
      ],
    );
  }

  Widget _buildCommentCard(Comment comment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _navigateToProfile(comment.userId),
              child: Row(
                children: [
                  UserAvatar(username: comment.username, size: 28),
                  const SizedBox(width: 8),
                  Text(comment.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(comment.timeAgo, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(comment.content),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isSubmitting ? null : _submitComment,
              icon: _isSubmitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
