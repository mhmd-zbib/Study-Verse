/// Profile screen.
/// Displays user profile with posts, followers, and following.
library;

import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';
import '../../features/profile/models/profile.dart';
import '../../features/profile/models/follower.dart';
import '../../features/profile/services/profile_service.dart';
import '../../features/posts/models/post.dart';
import '../../features/posts/services/post_service.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/error_display.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/utils/snackbar_util.dart';
import 'post_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final _profileService = ProfileService.instance;
  final _postService = PostService.instance;
  
  late TabController _tabController;

  Profile? _profile;
  List<Post> _posts = [];
  bool _isLoading = true;
  bool _isFollowLoading = false;
  String? _error;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initialize();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    _currentUserId = await LocalStorage.getUserId();
    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final profileResult = await _profileService.getProfile(widget.userId);
    final postsResult = await _postService.getUserPosts(widget.userId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (profileResult.isSuccess && profileResult.data != null) {
          _profile = profileResult.data;
          _posts = postsResult.data?.posts ?? [];
        } else {
          _error = profileResult.message;
        }
      });
    }
  }

  Future<void> _toggleFollow() async {
    if (_profile == null) return;

    setState(() => _isFollowLoading = true);

    final result = _profile!.isFollowing
        ? await _profileService.unfollow(widget.userId)
        : await _profileService.follow(widget.userId);

    setState(() => _isFollowLoading = false);

    if (result.isSuccess) {
      await _loadProfile();
    } else if (mounted) {
      SnackbarUtil.showError(context, result.message);
    }
  }

  void _showFollowersList() => _showUserList('Followers', true);
  void _showFollowingList() => _showUserList('Following', false);

  Future<void> _showUserList(String title, bool isFollowers) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => _UserListSheet(
          title: title,
          userId: widget.userId,
          isFollowers: isFollowers,
          scrollController: controller,
          onUserTap: (id) {
            Navigator.pop(ctx);
            _navigateToProfile(id);
          },
        ),
      ),
    );
  }

  void _navigateToProfile(int userId) {
    if (userId == widget.userId) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
    );
  }

  void _navigateToPost(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
    );
  }

  bool get _isOwnProfile => _currentUserId == widget.userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_profile?.username ?? 'Profile')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingIndicator();
    if (_error != null) return ErrorDisplay(message: _error!, onRetry: _loadProfile);
    if (_profile == null) return const ErrorDisplay(message: 'Profile not found');

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildProfileHeader()),
          SliverToBoxAdapter(child: _buildStats()),
          SliverToBoxAdapter(child: _buildTabBar()),
          SliverFillRemaining(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          UserAvatar(username: _profile!.username, size: 80),
          const SizedBox(height: 12),
          Text(
            _profile!.username,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          if (_profile!.bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _profile!.bio,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 16),
          if (!_isOwnProfile) _buildFollowButton(),
        ],
      ),
    );
  }

  Widget _buildFollowButton() {
    return SizedBox(
      width: 150,
      child: ElevatedButton(
        onPressed: _isFollowLoading ? null : _toggleFollow,
        style: ElevatedButton.styleFrom(
          backgroundColor: _profile!.isFollowing ? Colors.grey[300] : Theme.of(context).primaryColor,
          foregroundColor: _profile!.isFollowing ? Colors.black : Colors.white,
        ),
        child: _isFollowLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(_profile!.isFollowing ? 'Unfollow' : 'Follow'),
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(_posts.length.toString(), 'Posts', null),
        _buildStatItem(_profile!.followersCount.toString(), 'Followers', _showFollowersList),
        _buildStatItem(_profile!.followingCount.toString(), 'Following', _showFollowingList),
      ],
    );
  }

  Widget _buildStatItem(String count, String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(count, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      tabs: const [
        Tab(icon: Icon(Icons.grid_on)),
        Tab(icon: Icon(Icons.list)),
        Tab(icon: Icon(Icons.info_outline)),
      ],
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildPostsGrid(),
        _buildPostsList(),
        _buildAboutSection(),
      ],
    );
  }

  Widget _buildPostsGrid() {
    if (_posts.isEmpty) {
      return const EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No posts yet',
        subtitle: 'Posts will appear here',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: _posts.length,
      itemBuilder: (_, index) => _buildGridItem(_posts[index]),
    );
  }

  Widget _buildGridItem(Post post) {
    return GestureDetector(
      onTap: () => _navigateToPost(post),
      child: Container(
        color: Colors.grey[200],
        child: post.hasImage
            ? Image.network(post.imageUrl!, fit: BoxFit.cover)
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    post.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildPostsList() {
    if (_posts.isEmpty) {
      return const EmptyState(
        icon: Icons.article_outlined,
        title: 'No posts yet',
        subtitle: 'Posts will appear here',
      );
    }

    return ListView.builder(
      itemCount: _posts.length,
      itemBuilder: (_, index) => _buildPostListItem(_posts[index]),
    );
  }

  Widget _buildPostListItem(Post post) {
    return ListTile(
      onTap: () => _navigateToPost(post),
      leading: post.hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(post.imageUrl!, width: 50, height: 50, fit: BoxFit.cover),
            )
          : const Icon(Icons.article),
      title: Text(post.title ?? post.content, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${post.score} votes • ${post.commentCount} comments'),
    );
  }

  Widget _buildAboutSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAboutItem(Icons.calendar_today, 'Joined', _profile!.createdAt),
          _buildAboutItem(Icons.email_outlined, 'Email', _profile!.email),
        ],
      ),
    );
  }

  Widget _buildAboutItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Text(value),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserListSheet extends StatefulWidget {
  final String title;
  final int userId;
  final bool isFollowers;
  final ScrollController scrollController;
  final Function(int) onUserTap;

  const _UserListSheet({
    required this.title,
    required this.userId,
    required this.isFollowers,
    required this.scrollController,
    required this.onUserTap,
  });

  @override
  State<_UserListSheet> createState() => _UserListSheetState();
}

class _UserListSheetState extends State<_UserListSheet> {
  final _profileService = ProfileService.instance;

  List<Follower> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final result = widget.isFollowers
        ? await _profileService.getFollowers(widget.userId)
        : await _profileService.getFollowing(widget.userId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _users = result.data ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const Divider(height: 1),
        Expanded(
          child: _isLoading
              ? const LoadingIndicator()
              : _users.isEmpty
                  ? Center(child: Text('No ${widget.title.toLowerCase()} yet'))
                  : ListView.builder(
                      controller: widget.scrollController,
                      itemCount: _users.length,
                      itemBuilder: (_, index) => _buildUserTile(_users[index]),
                    ),
        ),
      ],
    );
  }

  Widget _buildUserTile(Follower user) {
    return ListTile(
      leading: UserAvatar(username: user.username, size: 40),
      title: Text(user.username),
      onTap: () => widget.onUserTap(user.id),
    );
  }
}
