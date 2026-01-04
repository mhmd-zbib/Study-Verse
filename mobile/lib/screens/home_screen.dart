/// Home screen.
/// Displays the main post feed with voting and navigation.
library;

import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';
import '../../features/posts/models/post.dart';
import '../../features/posts/services/post_service.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/error_display.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/vote_button.dart';
import '../../shared/utils/snackbar_util.dart';
import '../../shared/utils/clipboard_util.dart';
import 'login_screen.dart';
import 'post_detail_screen.dart';
import 'create_post_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _postService = PostService.instance;
  final _scrollController = ScrollController();

  List<Post> _posts = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _currentPage = 1;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    _currentUserId = await LocalStorage.getUserId();
    _scrollController.addListener(_onScroll);
    await _loadPosts();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMorePosts();
    }
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _postService.getPosts(page: 1);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.isSuccess && result.data != null) {
          _posts = result.data!.posts;
          _currentPage = 1;
          _hasMore = result.data!.posts.length >= 10;
        } else {
          _error = result.message;
        }
      });
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    final result = await _postService.getPosts(page: _currentPage + 1);

    if (mounted) {
      setState(() {
        _isLoadingMore = false;
        if (result.isSuccess && result.data != null) {
          _posts.addAll(result.data!.posts);
          _currentPage++;
          _hasMore = result.data!.posts.length >= 10;
        }
      });
    }
  }

  Future<void> _handleVote(Post post, bool isUpvote) async {
    final result = isUpvote
        ? await _postService.upvotePost(post.id)
        : await _postService.downvotePost(post.id);

    if (result.isSuccess) {
      await _refreshPost(post.id);
    } else if (mounted) {
      SnackbarUtil.showError(context, result.message);
    }
  }

  Future<void> _refreshPost(int postId) async {
    final result = await _postService.getPost(postId);
    if (result.isSuccess && result.data != null && mounted) {
      setState(() {
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index != -1) _posts[index] = result.data!;
      });
    }
  }

  void _sharePost(Post post) {
    final url = _postService.getShareUrl(post.id);
    ClipboardUtil.copyToClipboard(context, url, 'Post link copied!');
  }

  void _navigateToProfile() {
    if (_currentUserId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfileScreen(userId: _currentUserId!)),
      );
    }
  }

  void _navigateToPostDetail(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
    ).then((_) => _refreshPost(post.id));
  }

  void _navigateToCreatePost() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    ).then((created) {
      if (created == true) _loadPosts();
    });
  }

  Future<void> _handleLogout() async {
    await LocalStorage.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreatePost,
        child: const Icon(Icons.add),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Study Verse'),
      actions: [
        IconButton(icon: const Icon(Icons.person), onPressed: _navigateToProfile),
        IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingIndicator();
    if (_error != null) return ErrorDisplay(message: _error!, onRetry: _loadPosts);
    if (_posts.isEmpty) {
      return EmptyState(
        icon: Icons.article_outlined,
        title: 'No posts yet',
        subtitle: 'Be the first to share something!',
        actionLabel: 'Create Post',
        onAction: _navigateToCreatePost,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPosts,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: _posts.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildPostCard(_posts[index]);
        },
      ),
    );
  }

  Widget _buildPostCard(Post post) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () => _navigateToPostDetail(post),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPostHeader(post),
              if (post.hasTitle) ...[
                const SizedBox(height: 8),
                _buildPostTitle(post),
              ],
              const SizedBox(height: 8),
              _buildPostContent(post),
              if (post.hasImage) ...[
                const SizedBox(height: 8),
                _buildPostImage(post),
              ],
              const SizedBox(height: 12),
              _buildPostActions(post),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostHeader(Post post) {
    return Row(
      children: [
        UserAvatar(username: post.username, size: 32),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(post.username, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(post.timeAgo, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPostTitle(Post post) {
    return Text(
      post.title!,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildPostContent(Post post) {
    return Text(
      post.content,
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPostImage(Post post) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        post.imageUrl!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 100,
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image),
        ),
      ),
    );
  }

  Widget _buildPostActions(Post post) {
    return Row(
      children: [
        VoteButton(
          icon: Icons.arrow_upward,
          count: post.upvotes,
          isActive: post.userVote == 1,
          activeColor: Colors.orange,
          onPressed: () => _handleVote(post, true),
        ),
        const SizedBox(width: 4),
        Text(post.score.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 4),
        VoteButton(
          icon: Icons.arrow_downward,
          count: post.downvotes,
          isActive: post.userVote == -1,
          activeColor: Colors.blue,
          onPressed: () => _handleVote(post, false),
        ),
        const SizedBox(width: 16),
        _buildActionButton(Icons.comment_outlined, post.commentCount.toString()),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.share_outlined, size: 20),
          onPressed: () => _sharePost(post),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}
