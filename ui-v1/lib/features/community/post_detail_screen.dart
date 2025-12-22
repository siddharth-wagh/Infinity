import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/community_service.dart';

/// Full post view with comments
class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _communityService = CommunityService();
  final _commentController = TextEditingController();
  final _scrollController = ScrollController();
  
  CommunityPost? _post;
  List<CommunityComment> _comments = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _replyingToId;
  String? _replyingToName;

  static const _primaryOrange = Color(0xFFFF6B35);
  static const _darkBg = Color(0xFF0A0A0A);
  static const _cardBg = Color(0xFF151515);
  static const _surfaceBg = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() async {
    setState(() => _isLoading = true);
    
    final post = await _communityService.getPost(widget.postId);
    final comments = await _communityService.getComments(widget.postId);
    
    if (mounted) {
      setState(() {
        _post = post;
        _comments = comments;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty || _isSubmitting) return;
    
    setState(() => _isSubmitting = true);
    
    final comment = await _communityService.addComment(
      postId: widget.postId,
      content: content,
      parentId: _replyingToId,
    );
    
    if (comment != null && mounted) {
      setState(() {
        _comments.add(comment);
        _commentController.clear();
        _replyingToId = null;
        _replyingToName = null;
        _isSubmitting = false;
      });
      
      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    } else {
      setState(() => _isSubmitting = false);
    }
  }

  void _startReply(CommunityComment comment) {
    setState(() {
      _replyingToId = comment.id;
      _replyingToName = comment.displayAuthorName;
    });
    FocusScope.of(context).requestFocus(FocusNode());
  }

  void _cancelReply() {
    setState(() {
      _replyingToId = null;
      _replyingToName = null;
    });
  }

  Future<void> _toggleLike() async {
    if (_post == null) return;
    
    final liked = await _communityService.togglePostLike(_post!.id);
    setState(() {
      _post!.isLikedByCurrentUser = liked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryOrange))
          : _post == null
              ? _buildErrorState()
              : Column(
                  children: [
                    Expanded(child: _buildContent()),
                    _buildCommentInput(),
                  ],
                ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _darkBg,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Discussion',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      actions: [
        if (_post != null) ...[
          IconButton(
            icon: Icon(
              _post!.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _post!.isBookmarked ? _primaryOrange : Colors.white70,
            ),
            onPressed: () async {
              await _communityService.toggleBookmark(_post!.id);
              setState(() => _post!.isBookmarked = !_post!.isBookmarked);
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: _cardBg,
            onSelected: (value) {
              switch (value) {
                case 'share':
                  Clipboard.setData(ClipboardData(text: _post!.title));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Post link copied!')),
                  );
                  break;
                case 'report':
                  // TODO: Report functionality
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 18, color: Colors.white70),
                    SizedBox(width: 10),
                    Text('Share', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 18, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Report', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Post not found',
            style: TextStyle(color: Colors.white.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post content
          _buildPostContent(),
          
          const SizedBox(height: 24),
          
          // Divider
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.1),
          ),
          
          const SizedBox(height: 20),
          
          // Comments header
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline, color: _primaryOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_comments.length} Comments',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Comments list
          if (_comments.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No comments yet. Be the first to share your thoughts!',
                  style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ..._comments.map((comment) => _buildCommentTile(comment)),
          
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPostContent() {
    final post = _post!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Author row
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: _primaryOrange.withOpacity(0.2),
              backgroundImage: post.author?.avatarUrl != null
                  ? NetworkImage(post.author!.avatarUrl!)
                  : null,
              child: post.author?.avatarUrl == null
                  ? Text(
                      post.displayAuthorName[0].toUpperCase(),
                      style: const TextStyle(
                        color: _primaryOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.displayAuthorName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    post.timeAgo,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (post.category != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _parseColor(post.category!.color).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  post.category!.name,
                  style: TextStyle(
                    color: _parseColor(post.category!.color),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 20),
        
        // Title
        Text(
          post.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Content
        Text(
          post.content,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 15,
            height: 1.7,
          ),
        ),
        
        // Tags
        if (post.tags.isNotEmpty) ...[
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: post.tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _primaryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _primaryOrange.withOpacity(0.3)),
                ),
                child: Text(
                  '#$tag',
                  style: TextStyle(
                    color: _primaryOrange.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        
        const SizedBox(height: 24),
        
        // Stats & actions
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _surfaceBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildStatItem(Icons.visibility_outlined, '${post.viewCount} views'),
              const SizedBox(width: 24),
              _buildStatItem(Icons.chat_bubble_outline, '${post.commentCount} comments'),
              const Spacer(),
              _buildActionButton(
                icon: post.isLikedByCurrentUser ? Icons.favorite : Icons.favorite_border,
                label: '${post.likeCount}',
                color: post.isLikedByCurrentUser ? Colors.red : Colors.white54,
                onTap: _toggleLike,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white38),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentTile(CommunityComment comment) {
    final isReply = comment.parentId != null;
    
    return Container(
      margin: EdgeInsets.only(
        bottom: 12,
        left: isReply ? 40 : 0,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author row
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: _primaryOrange.withOpacity(0.2),
                child: Text(
                  comment.displayAuthorName[0].toUpperCase(),
                  style: const TextStyle(
                    color: _primaryOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                comment.displayAuthorName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                comment.timeAgo,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 10),
          
          // Content
          Text(
            comment.content,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 10),
          
          // Actions
          Row(
            children: [
              InkWell(
                onTap: () async {
                  final liked = await _communityService.toggleCommentLike(comment.id);
                  setState(() => comment.isLikedByCurrentUser = liked);
                },
                child: Row(
                  children: [
                    Icon(
                      comment.isLikedByCurrentUser ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: comment.isLikedByCurrentUser ? Colors.red : Colors.white38,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${comment.likeCount}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: () => _startReply(comment),
                child: Row(
                  children: [
                    Icon(Icons.reply, size: 16, color: Colors.white38),
                    const SizedBox(width: 4),
                    Text(
                      'Reply',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: _cardBg,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Reply indicator
          if (_replyingToName != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _primaryOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.reply, size: 16, color: _primaryOrange),
                  const SizedBox(width: 8),
                  Text(
                    'Replying to $_replyingToName',
                    style: const TextStyle(
                      color: _primaryOrange,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: _cancelReply,
                    child: const Icon(Icons.close, size: 16, color: _primaryOrange),
                  ),
                ],
              ),
            ),
          
          // Input field
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: _surfaceBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 4,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Write a comment...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: const BoxDecoration(
                  color: _primaryOrange,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white),
                  onPressed: _isSubmitting ? null : _submitComment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _primaryOrange;
    }
  }
}











