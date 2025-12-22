import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for MFD Community - Social Forum features
class CommunityService {
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;
  CommunityService._internal();

  final _supabase = Supabase.instance.client;
  
  String? get currentUserId => _supabase.auth.currentUser?.id;

  // ============================================================================
  // CATEGORIES
  // ============================================================================

  Future<List<CommunityCategory>> getCategories() async {
    try {
      final response = await _supabase
          .from('community_categories')
          .select()
          .eq('is_active', true)
          .order('sort_order');
      
      return (response as List)
          .map((c) => CommunityCategory.fromJson(c))
          .toList();
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      return [];
    }
  }

  // ============================================================================
  // POSTS
  // ============================================================================

  /// Get posts with optional filters
  Future<List<CommunityPost>> getPosts({
    String? categoryId,
    String? authorId,
    String? searchQuery,
    PostSortBy sortBy = PostSortBy.recent,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query = _supabase
          .from('community_posts')
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            ),
            category:category_id (
              id,
              name,
              slug,
              icon,
              color
            )
          ''');
      
      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }
      
      if (authorId != null) {
        query = query.eq('author_id', authorId);
      }
      
      // Determine sort column
      String orderColumn;
      switch (sortBy) {
        case PostSortBy.recent:
          orderColumn = 'created_at';
          break;
        case PostSortBy.popular:
          orderColumn = 'like_count';
          break;
        case PostSortBy.trending:
          orderColumn = 'last_activity_at';
          break;
        case PostSortBy.mostComments:
          orderColumn = 'comment_count';
          break;
      }
      
      final response = await query
          .order(orderColumn, ascending: false)
          .range(offset, offset + limit - 1);
      
      final posts = (response as List)
          .map((p) => CommunityPost.fromJson(p))
          .toList();
      
      // Check if user has liked each post
      if (currentUserId != null && posts.isNotEmpty) {
        final postIds = posts.map((p) => p.id).toList();
        final reactions = await _supabase
            .from('community_reactions')
            .select('post_id')
            .eq('user_id', currentUserId!)
            .inFilter('post_id', postIds);
        
        final likedPostIds = (reactions as List)
            .map((r) => r['post_id'] as String)
            .toSet();
        
        for (final post in posts) {
          post.isLikedByCurrentUser = likedPostIds.contains(post.id);
        }
      }
      
      return posts;
    } catch (e) {
      debugPrint('Error fetching posts: $e');
      return [];
    }
  }

  /// Get a single post with full details
  Future<CommunityPost?> getPost(String postId) async {
    try {
      final response = await _supabase
          .from('community_posts')
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            ),
            category:category_id (
              id,
              name,
              slug,
              icon,
              color
            )
          ''')
          .eq('id', postId)
          .single();
      
      final post = CommunityPost.fromJson(response);
      
      // Increment view count
      await _supabase
          .from('community_posts')
          .update({'view_count': post.viewCount + 1})
          .eq('id', postId);
      
      // Check if liked
      if (currentUserId != null) {
        final reaction = await _supabase
            .from('community_reactions')
            .select()
            .eq('user_id', currentUserId!)
            .eq('post_id', postId)
            .maybeSingle();
        post.isLikedByCurrentUser = reaction != null;
      }
      
      return post;
    } catch (e) {
      debugPrint('Error fetching post: $e');
      return null;
    }
  }

  /// Create a new post
  Future<CommunityPost?> createPost({
    required String title,
    required String content,
    String? categoryId,
    List<String>? tags,
    bool isAnonymous = false,
  }) async {
    if (currentUserId == null) return null;
    
    try {
      final data = {
        'author_id': currentUserId,
        'title': title,
        'content': content,
        'category_id': categoryId,
        'tags': tags ?? [],
        'is_anonymous': isAnonymous,
      };
      
      final response = await _supabase
          .from('community_posts')
          .insert(data)
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            ),
            category:category_id (
              id,
              name,
              slug,
              icon,
              color
            )
          ''')
          .single();
      
      return CommunityPost.fromJson(response);
    } catch (e) {
      debugPrint('Error creating post: $e');
      return null;
    }
  }

  /// Update a post
  Future<bool> updatePost(String postId, {String? title, String? content}) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (content != null) data['content'] = content;
      
      await _supabase
          .from('community_posts')
          .update(data)
          .eq('id', postId)
          .eq('author_id', currentUserId!);
      
      return true;
    } catch (e) {
      debugPrint('Error updating post: $e');
      return false;
    }
  }

  /// Delete a post
  Future<bool> deletePost(String postId) async {
    try {
      await _supabase
          .from('community_posts')
          .delete()
          .eq('id', postId)
          .eq('author_id', currentUserId!);
      
      return true;
    } catch (e) {
      debugPrint('Error deleting post: $e');
      return false;
    }
  }

  // ============================================================================
  // COMMENTS
  // ============================================================================

  /// Get comments for a post
  Future<List<CommunityComment>> getComments(String postId) async {
    try {
      final response = await _supabase
          .from('community_comments')
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            )
          ''')
          .eq('post_id', postId)
          .order('created_at');
      
      final comments = (response as List)
          .map((c) => CommunityComment.fromJson(c))
          .toList();
      
      // Check likes
      if (currentUserId != null && comments.isNotEmpty) {
        final commentIds = comments.map((c) => c.id).toList();
        final reactions = await _supabase
            .from('community_reactions')
            .select('comment_id')
            .eq('user_id', currentUserId!)
            .inFilter('comment_id', commentIds);
        
        final likedIds = (reactions as List)
            .map((r) => r['comment_id'] as String)
            .toSet();
        
        for (final comment in comments) {
          comment.isLikedByCurrentUser = likedIds.contains(comment.id);
        }
      }
      
      return comments;
    } catch (e) {
      debugPrint('Error fetching comments: $e');
      return [];
    }
  }

  /// Add a comment
  Future<CommunityComment?> addComment({
    required String postId,
    required String content,
    String? parentId,
    bool isAnonymous = false,
  }) async {
    if (currentUserId == null) return null;
    
    try {
      final response = await _supabase
          .from('community_comments')
          .insert({
            'post_id': postId,
            'author_id': currentUserId,
            'content': content,
            'parent_id': parentId,
            'is_anonymous': isAnonymous,
          })
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            )
          ''')
          .single();
      
      return CommunityComment.fromJson(response);
    } catch (e) {
      debugPrint('Error adding comment: $e');
      return null;
    }
  }

  /// Delete a comment
  Future<bool> deleteComment(String commentId) async {
    try {
      await _supabase
          .from('community_comments')
          .delete()
          .eq('id', commentId)
          .eq('author_id', currentUserId!);
      
      return true;
    } catch (e) {
      debugPrint('Error deleting comment: $e');
      return false;
    }
  }

  // ============================================================================
  // REACTIONS (Likes)
  // ============================================================================

  /// Toggle like on a post
  Future<bool> togglePostLike(String postId) async {
    if (currentUserId == null) return false;
    
    try {
      // Check if already liked
      final existing = await _supabase
          .from('community_reactions')
          .select()
          .eq('user_id', currentUserId!)
          .eq('post_id', postId)
          .maybeSingle();
      
      if (existing != null) {
        // Unlike
        await _supabase
            .from('community_reactions')
            .delete()
            .eq('id', existing['id']);
        return false;
      } else {
        // Like
        await _supabase.from('community_reactions').insert({
          'user_id': currentUserId,
          'post_id': postId,
          'reaction_type': 'like',
        });
        return true;
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
      return false;
    }
  }

  /// Toggle like on a comment
  Future<bool> toggleCommentLike(String commentId) async {
    if (currentUserId == null) return false;
    
    try {
      final existing = await _supabase
          .from('community_reactions')
          .select()
          .eq('user_id', currentUserId!)
          .eq('comment_id', commentId)
          .maybeSingle();
      
      if (existing != null) {
        await _supabase
            .from('community_reactions')
            .delete()
            .eq('id', existing['id']);
        return false;
      } else {
        await _supabase.from('community_reactions').insert({
          'user_id': currentUserId,
          'comment_id': commentId,
          'reaction_type': 'like',
        });
        return true;
      }
    } catch (e) {
      debugPrint('Error toggling comment like: $e');
      return false;
    }
  }

  // ============================================================================
  // BOOKMARKS
  // ============================================================================

  Future<List<CommunityPost>> getBookmarkedPosts() async {
    if (currentUserId == null) return [];
    
    try {
      final response = await _supabase
          .from('community_bookmarks')
          .select('''
            post:post_id (
              *,
              author:author_id (
                id,
                email,
                raw_user_meta_data
              ),
              category:category_id (
                id,
                name,
                slug,
                icon,
                color
              )
            )
          ''')
          .eq('user_id', currentUserId!)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((b) => CommunityPost.fromJson(b['post']))
          .toList();
    } catch (e) {
      debugPrint('Error fetching bookmarks: $e');
      return [];
    }
  }

  Future<bool> toggleBookmark(String postId) async {
    if (currentUserId == null) return false;
    
    try {
      final existing = await _supabase
          .from('community_bookmarks')
          .select()
          .eq('user_id', currentUserId!)
          .eq('post_id', postId)
          .maybeSingle();
      
      if (existing != null) {
        await _supabase
            .from('community_bookmarks')
            .delete()
            .eq('id', existing['id']);
        return false;
      } else {
        await _supabase.from('community_bookmarks').insert({
          'user_id': currentUserId,
          'post_id': postId,
        });
        return true;
      }
    } catch (e) {
      debugPrint('Error toggling bookmark: $e');
      return false;
    }
  }

  // ============================================================================
  // PROFILE
  // ============================================================================

  Future<CommunityProfile?> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('community_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      
      if (response == null) return null;
      return CommunityProfile.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching profile: $e');
      return null;
    }
  }

  Future<bool> updateProfile({
    String? displayName,
    String? bio,
    String? location,
    int? experienceYears,
    List<String>? specializations,
  }) async {
    if (currentUserId == null) return false;
    
    try {
      final data = <String, dynamic>{};
      if (displayName != null) data['display_name'] = displayName;
      if (bio != null) data['bio'] = bio;
      if (location != null) data['location'] = location;
      if (experienceYears != null) data['experience_years'] = experienceYears;
      if (specializations != null) data['specializations'] = specializations;
      
      await _supabase
          .from('community_profiles')
          .upsert({
            'user_id': currentUserId,
            ...data,
          });
      
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  // ============================================================================
  // SEARCH
  // ============================================================================

  Future<List<CommunityPost>> searchPosts(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return [];
    
    try {
      final response = await _supabase
          .from('community_posts')
          .select('''
            *,
            author:author_id (
              id,
              email,
              raw_user_meta_data
            ),
            category:category_id (
              id,
              name,
              slug,
              icon,
              color
            )
          ''')
          .or('title.ilike.%$query%,content.ilike.%$query%')
          .order('created_at', ascending: false)
          .limit(limit);
      
      return (response as List)
          .map((p) => CommunityPost.fromJson(p))
          .toList();
    } catch (e) {
      debugPrint('Error searching posts: $e');
      return [];
    }
  }

  // ============================================================================
  // REAL-TIME SUBSCRIPTIONS
  // ============================================================================

  StreamSubscription? subscribeToPost(
    String postId,
    void Function(CommunityPost) onUpdate,
  ) {
    return _supabase
        .from('community_posts')
        .stream(primaryKey: ['id'])
        .eq('id', postId)
        .listen((data) {
          if (data.isNotEmpty) {
            onUpdate(CommunityPost.fromJson(data.first));
          }
        });
  }

  StreamSubscription? subscribeToComments(
    String postId,
    void Function(List<Map<String, dynamic>>) onUpdate,
  ) {
    return _supabase
        .from('community_comments')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .listen(onUpdate);
  }
}

// ============================================================================
// DATA MODELS
// ============================================================================

enum PostSortBy { recent, popular, trending, mostComments }

class CommunityCategory {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String icon;
  final String color;
  final int sortOrder;

  CommunityCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.icon,
    required this.color,
    required this.sortOrder,
  });

  factory CommunityCategory.fromJson(Map<String, dynamic> json) {
    return CommunityCategory(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      icon: json['icon'] ?? 'forum',
      color: json['color'] ?? '#FF6B35',
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}

class CommunityPost {
  final String id;
  final String authorId;
  final String? categoryId;
  final String title;
  final String content;
  final String? contentHtml;
  final List<String> attachments;
  final bool isPinned;
  final bool isLocked;
  final bool isAnonymous;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastActivityAt;
  
  // Joined data
  final CommunityAuthor? author;
  final CommunityCategory? category;
  
  // UI state
  bool isLikedByCurrentUser;
  bool isBookmarked;

  CommunityPost({
    required this.id,
    required this.authorId,
    this.categoryId,
    required this.title,
    required this.content,
    this.contentHtml,
    this.attachments = const [],
    this.isPinned = false,
    this.isLocked = false,
    this.isAnonymous = false,
    this.viewCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    required this.lastActivityAt,
    this.author,
    this.category,
    this.isLikedByCurrentUser = false,
    this.isBookmarked = false,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: json['id'],
      authorId: json['author_id'],
      categoryId: json['category_id'],
      title: json['title'],
      content: json['content'],
      contentHtml: json['content_html'],
      attachments: List<String>.from(json['attachments'] ?? []),
      isPinned: json['is_pinned'] ?? false,
      isLocked: json['is_locked'] ?? false,
      isAnonymous: json['is_anonymous'] ?? false,
      viewCount: json['view_count'] ?? 0,
      likeCount: json['like_count'] ?? 0,
      commentCount: json['comment_count'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      lastActivityAt: DateTime.parse(json['last_activity_at']),
      author: json['author'] != null ? CommunityAuthor.fromJson(json['author']) : null,
      category: json['category'] != null ? CommunityCategory.fromJson(json['category']) : null,
    );
  }

  String get displayAuthorName {
    if (isAnonymous) return 'Anonymous MFD';
    return author?.displayName ?? 'Unknown User';
  }

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return '${(diff.inDays / 30).floor()}mo ago';
  }
}

class CommunityComment {
  final String id;
  final String postId;
  final String authorId;
  final String? parentId;
  final String content;
  final String? contentHtml;
  final bool isAnonymous;
  final int likeCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  final CommunityAuthor? author;
  bool isLikedByCurrentUser;

  CommunityComment({
    required this.id,
    required this.postId,
    required this.authorId,
    this.parentId,
    required this.content,
    this.contentHtml,
    this.isAnonymous = false,
    this.likeCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.author,
    this.isLikedByCurrentUser = false,
  });

  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    return CommunityComment(
      id: json['id'],
      postId: json['post_id'],
      authorId: json['author_id'],
      parentId: json['parent_id'],
      content: json['content'],
      contentHtml: json['content_html'],
      isAnonymous: json['is_anonymous'] ?? false,
      likeCount: json['like_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      author: json['author'] != null ? CommunityAuthor.fromJson(json['author']) : null,
    );
  }

  String get displayAuthorName {
    if (isAnonymous) return 'Anonymous MFD';
    return author?.displayName ?? 'Unknown User';
  }

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 30).floor()}mo ago';
  }
}

class CommunityAuthor {
  final String id;
  final String? email;
  final String? displayName;
  final String? avatarUrl;

  CommunityAuthor({
    required this.id,
    this.email,
    this.displayName,
    this.avatarUrl,
  });

  factory CommunityAuthor.fromJson(Map<String, dynamic> json) {
    final metadata = json['raw_user_meta_data'] as Map<String, dynamic>? ?? {};
    return CommunityAuthor(
      id: json['id'],
      email: json['email'],
      displayName: metadata['full_name'] ?? metadata['name'] ?? json['email']?.split('@').first,
      avatarUrl: metadata['avatar_url'],
    );
  }
}

class CommunityProfile {
  final String userId;
  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final String? location;
  final int? experienceYears;
  final List<String> specializations;
  final int postCount;
  final int commentCount;
  final int reputationScore;
  final List<dynamic> badges;
  final bool isVerified;
  final DateTime createdAt;

  CommunityProfile({
    required this.userId,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.location,
    this.experienceYears,
    this.specializations = const [],
    this.postCount = 0,
    this.commentCount = 0,
    this.reputationScore = 0,
    this.badges = const [],
    this.isVerified = false,
    required this.createdAt,
  });

  factory CommunityProfile.fromJson(Map<String, dynamic> json) {
    return CommunityProfile(
      userId: json['user_id'],
      displayName: json['display_name'],
      bio: json['bio'],
      avatarUrl: json['avatar_url'],
      location: json['location'],
      experienceYears: json['experience_years'],
      specializations: List<String>.from(json['specializations'] ?? []),
      postCount: json['post_count'] ?? 0,
      commentCount: json['comment_count'] ?? 0,
      reputationScore: json['reputation_score'] ?? 0,
      badges: json['badges'] ?? [],
      isVerified: json['is_verified'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}


