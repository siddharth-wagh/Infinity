import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../services/community_service.dart';
import 'widgets/post_card.dart';
import 'widgets/category_chip.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';

/// MFD Community - Social Forum Home Screen
class CommunityHomeScreen extends ConsumerStatefulWidget {
  const CommunityHomeScreen({super.key});

  @override
  ConsumerState<CommunityHomeScreen> createState() => _CommunityHomeScreenState();
}

class _CommunityHomeScreenState extends ConsumerState<CommunityHomeScreen>
    with SingleTickerProviderStateMixin {
  
  final _communityService = CommunityService();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  
  late TabController _tabController;
  
  List<CommunityCategory> _categories = [];
  List<CommunityPost> _posts = [];
  String? _selectedCategoryId;
  PostSortBy _sortBy = PostSortBy.recent;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String _searchQuery = '';

  // Theme colors
  static const _primaryOrange = Color(0xFFFF6B35);
  static const _darkBg = Color(0xFF0A0A0A);
  static const _cardBg = Color(0xFF151515);
  static const _surfaceBg = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _sortBy = PostSortBy.recent;
            break;
          case 1:
            _sortBy = PostSortBy.trending;
            break;
          case 2:
            _sortBy = PostSortBy.popular;
            break;
          case 3:
            _sortBy = PostSortBy.mostComments;
            break;
        }
      });
      _refreshPosts();
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMorePosts();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final categories = await _communityService.getCategories();
    final posts = await _communityService.getPosts(
      sortBy: _sortBy,
      categoryId: _selectedCategoryId,
    );
    
    if (mounted) {
      setState(() {
        _categories = categories;
        _posts = posts;
        _isLoading = false;
        _hasMore = posts.length >= 20;
      });
    }
  }

  Future<void> _refreshPosts() async {
    final posts = await _communityService.getPosts(
      sortBy: _sortBy,
      categoryId: _selectedCategoryId,
      searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
    );
    
    if (mounted) {
      setState(() {
        _posts = posts;
        _hasMore = posts.length >= 20;
      });
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || !_hasMore) return;
    
    setState(() => _isLoadingMore = true);
    
    final morePosts = await _communityService.getPosts(
      sortBy: _sortBy,
      categoryId: _selectedCategoryId,
      offset: _posts.length,
    );
    
    if (mounted) {
      setState(() {
        _posts.addAll(morePosts);
        _isLoadingMore = false;
        _hasMore = morePosts.length >= 20;
      });
    }
  }

  void _onCategorySelected(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId == _selectedCategoryId ? null : categoryId;
    });
    _refreshPosts();
  }

  Future<void> _onSearch(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _refreshPosts();
      return;
    }
    
    final results = await _communityService.searchPosts(query);
    if (mounted) {
      setState(() => _posts = results);
    }
  }

  void _navigateToPost(CommunityPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostDetailScreen(postId: post.id),
      ),
    );
  }

  void _navigateToCreatePost() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePostScreen(
          categories: _categories,
          initialCategoryId: _selectedCategoryId,
        ),
      ),
    ).then((created) {
      if (created == true) {
        _refreshPosts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildAppBar(innerBoxIsScrolled),
          _buildSearchBar(),
          _buildCategoryChips(),
          _buildSortTabs(),
        ],
        body: _isLoading
            ? _buildLoadingState()
            : _posts.isEmpty
                ? _buildEmptyState()
                : _buildPostsList(),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildAppBar(bool innerBoxIsScrolled) {
    return SliverAppBar(
      backgroundColor: _darkBg,
      pinned: true,
      floating: true,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.go('/dashboard'),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primaryOrange, Color(0xFFFF8C42)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.forum, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MFD Community',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Connect • Learn • Grow',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_border, color: Colors.white70),
          tooltip: 'Saved Posts',
          onPressed: () {
            // TODO: Navigate to bookmarks
          },
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white70),
          tooltip: 'Notifications',
          onPressed: () {
            // TODO: Navigate to community notifications
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Container(
          decoration: BoxDecoration(
            color: _surfaceBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search discussions...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
              prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white54),
                      onPressed: () {
                        _searchController.clear();
                        _onSearch('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: _onSearch,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryChip(
                  label: 'All',
                  icon: Icons.grid_view,
                  color: _primaryOrange,
                  isSelected: _selectedCategoryId == null,
                  onTap: () => _onCategorySelected(null),
                ),
              );
            }
            
            final category = _categories[index - 1];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CategoryChip(
                label: category.name,
                icon: _getCategoryIcon(category.icon),
                color: _parseColor(category.color),
                isSelected: _selectedCategoryId == category.id,
                onTap: () => _onCategorySelected(category.id),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSortTabs() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SortTabsDelegate(
        TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: _primaryOrange,
          indicatorWeight: 3,
          labelColor: _primaryOrange,
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: '🕐 Recent'),
            Tab(text: '🔥 Trending'),
            Tab(text: '⭐ Popular'),
            Tab(text: '💬 Most Discussed'),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: _primaryOrange),
          const SizedBox(height: 16),
          Text(
            'Loading discussions...',
            style: TextStyle(color: Colors.white.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 80,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No posts found for "$_searchQuery"'
                : _selectedCategoryId != null
                    ? 'No posts in this category yet'
                    : 'No discussions yet',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to start a conversation!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _navigateToCreatePost,
            icon: const Icon(Icons.add),
            label: const Text('Create Post'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    return RefreshIndicator(
      onRefresh: _refreshPosts,
      color: _primaryOrange,
      backgroundColor: _cardBg,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _posts.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: _primaryOrange),
              ),
            );
          }
          
          final post = _posts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PostCard(
              post: post,
              onTap: () => _navigateToPost(post),
              onLike: () async {
                final liked = await _communityService.togglePostLike(post.id);
                setState(() {
                  post.isLikedByCurrentUser = liked;
                  if (liked) {
                    _posts[index] = CommunityPost(
                      id: post.id,
                      authorId: post.authorId,
                      categoryId: post.categoryId,
                      title: post.title,
                      content: post.content,
                      viewCount: post.viewCount,
                      likeCount: post.likeCount + 1,
                      commentCount: post.commentCount,
                      tags: post.tags,
                      createdAt: post.createdAt,
                      updatedAt: post.updatedAt,
                      lastActivityAt: post.lastActivityAt,
                      author: post.author,
                      category: post.category,
                      isLikedByCurrentUser: true,
                    );
                  }
                });
              },
              onBookmark: () async {
                await _communityService.toggleBookmark(post.id);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _navigateToCreatePost,
      backgroundColor: _primaryOrange,
      icon: const Icon(Icons.edit, color: Colors.white),
      label: const Text(
        'New Post',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'chat': return Icons.chat;
      case 'trending_up': return Icons.trending_up;
      case 'school': return Icons.school;
      case 'people': return Icons.people;
      case 'gavel': return Icons.gavel;
      case 'devices': return Icons.devices;
      case 'emoji_events': return Icons.emoji_events;
      case 'help': return Icons.help;
      case 'weekend': return Icons.weekend;
      default: return Icons.forum;
    }
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _primaryOrange;
    }
  }
}

class _SortTabsDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  
  _SortTabsDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFF0A0A0A),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}











