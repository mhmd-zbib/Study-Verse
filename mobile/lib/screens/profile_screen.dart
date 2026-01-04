import 'package:flutter/material.dart';
import '../models/profile_response.dart';
import '../models/post.dart';
import '../models/follower.dart';
import '../services/api_service.dart';
import '../models/post_list_response.dart';
import 'post_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  
  ProfileResponse? _profile;
  List<Post> _posts = [];
  bool _isLoadingProfile = true;
  bool _isLoadingPosts = true;
  bool _isFollowing = false;
  bool _isCheckingFollowing = true;
  String? _error;
  
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProfile();
    _loadUserPosts();
    _checkFollowingStatus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoadingProfile = true);
    final response = await _apiService.getUserProfile(widget.userId);
    
    if (mounted) {
      setState(() {
        _isLoadingProfile = false;
        if (response.isSuccess && response.data != null) {
          _profile = response.data;
        } else {
          _error = response.message;
        }
      });
    }
  }

  Future<void> _loadUserPosts() async {
    setState(() => _isLoadingPosts = true);
    final response = await _apiService.getPosts(page: 0, size: 50);
    
    if (mounted) {
      setState(() {
        _isLoadingPosts = false;
        if (response.isSuccess && response.data != null) {
          // Filter posts by this user
          _posts = response.data!.content.where((post) => post.userId == widget.userId).toList();
        }
      });
    }
  }

  Future<void> _checkFollowingStatus() async {
    setState(() => _isCheckingFollowing = true);
    final response = await _apiService.checkFollowing(widget.userId);
    
    if (mounted) {
      setState(() {
        _isCheckingFollowing = false;
        _isFollowing = response.data ?? false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    if (_isFollowing) {
      final response = await _apiService.unfollowUser(widget.userId);
      if (response.isSuccess) {
        setState(() => _isFollowing = false);
        _loadProfile(); // Refresh follower count
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unfollowed'), backgroundColor: Colors.orange),
        );
      }
    } else {
      final response = await _apiService.followUser(widget.userId);
      if (response.isSuccess) {
        setState(() => _isFollowing = true);
        _loadProfile(); // Refresh follower count
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Following!'), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _showFollowersList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FollowersListScreen(userId: widget.userId, title: 'Followers'),
      ),
    );
  }

  void _showFollowingList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FollowingListScreen(userId: widget.userId, title: 'Following'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_profile?.username ?? 'Profile'),
      ),
      body: _isLoadingProfile
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : _profile == null
                  ? const Center(child: Text('Profile not found'))
                  : Column(
                      children: [
                        // Profile Header
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Avatar
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: Text(
                                  _profile!.username[0].toUpperCase(),
                                  style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // Username
                              Text(
                                'u/${_profile!.username}',
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              
                              // Bio
                              if (_profile!.bio != null && _profile!.bio!.isNotEmpty)
                                Text(
                                  _profile!.bio!,
                                  style: TextStyle(color: Colors.grey[700]),
                                  textAlign: TextAlign.center,
                                ),
                              const SizedBox(height: 16),
                              
                              // Stats
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  GestureDetector(
                                    onTap: _showFollowersList,
                                    child: Column(
                                      children: [
                                        Text(
                                          _profile!.followersCount.toString(),
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          'Followers',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _showFollowingList,
                                    child: Column(
                                      children: [
                                        Text(
                                          _profile!.followingCount.toString(),
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          'Following',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        _posts.length.toString(),
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'Posts',
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              // Follow/Unfollow Button
                              if (!_isCheckingFollowing)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _toggleFollow,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isFollowing ? Colors.grey[300] : Theme.of(context).colorScheme.primary,
                                      foregroundColor: _isFollowing ? Colors.black : Colors.white,
                                    ),
                                    child: Text(_isFollowing ? 'Unfollow' : 'Follow'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        
                        const Divider(height: 1),
                        
                        // Posts List
                        Expanded(
                          child: _isLoadingPosts
                              ? const Center(child: CircularProgressIndicator())
                              : _posts.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No posts yet',
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: _posts.length,
                                      itemBuilder: (context, index) {
                                        final post = _posts[index];
                                        return _PostCard(post: post);
                                      },
                                    ),
                        ),
                      ],
                    ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PostDetailScreen(postId: post.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.title != null && post.title!.isNotEmpty) ...[
              Text(
                post.title!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              post.content,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.arrow_upward, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${post.upvotes - post.downvotes}', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(width: 16),
                Icon(Icons.comment, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${post.comments}', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Followers List Screen
class FollowersListScreen extends StatefulWidget {
  final int userId;
  final String title;

  const FollowersListScreen({super.key, required this.userId, required this.title});

  @override
  State<FollowersListScreen> createState() => _FollowersListScreenState();
}

class _FollowersListScreenState extends State<FollowersListScreen> {
  final _apiService = ApiService();
  List<Follower> _followers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFollowers();
  }

  Future<void> _loadFollowers() async {
    setState(() => _isLoading = true);
    final response = await _apiService.getFollowers(widget.userId);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.isSuccess && response.data != null) {
          _followers = response.data!;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _followers.isEmpty
              ? Center(child: Text('No ${widget.title.toLowerCase()} yet', style: TextStyle(color: Colors.grey[600])))
              : ListView.builder(
                  itemCount: _followers.length,
                  itemBuilder: (context, index) {
                    final follower = _followers[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(follower.username[0].toUpperCase()),
                      ),
                      title: Text(follower.username),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(userId: follower.userId),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}

// Following List Screen
class FollowingListScreen extends StatefulWidget {
  final int userId;
  final String title;

  const FollowingListScreen({super.key, required this.userId, required this.title});

  @override
  State<FollowingListScreen> createState() => _FollowingListScreenState();
}

class _FollowingListScreenState extends State<FollowingListScreen> {
  final _apiService = ApiService();
  List<Follower> _following = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFollowing();
  }

  Future<void> _loadFollowing() async {
    setState(() => _isLoading = true);
    final response = await _apiService.getFollowing(widget.userId);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.isSuccess && response.data != null) {
          _following = response.data!;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _following.isEmpty
              ? Center(child: Text('No ${widget.title.toLowerCase()} yet', style: TextStyle(color: Colors.grey[600])))
              : ListView.builder(
                  itemCount: _following.length,
                  itemBuilder: (context, index) {
                    final user = _following[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(user.username[0].toUpperCase()),
                      ),
                      title: Text(user.username),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(userId: user.userId),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
