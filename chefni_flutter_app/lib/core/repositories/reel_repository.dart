import '../network/api_client.dart';

class ReelItem {
  const ReelItem({
    required this.id,
    required this.title,
    required this.caption,
    required this.chef,
    required this.videoUrl,
    required this.durationSec,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    this.recipeId,
  });

  final String id;
  final String title;
  final String caption;
  final String chef;
  final String videoUrl;
  final int durationSec;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final String? recipeId;

  factory ReelItem.fromJson(Map<String, dynamic> json) => ReelItem(
        id: json['id']?.toString() ?? '',
        title: json['title'] as String? ?? '',
        caption: json['caption'] as String? ?? '',
        chef: json['chef'] as String? ?? '',
        videoUrl: json['video_url'] as String? ?? '',
        durationSec: (json['duration_sec'] as num?)?.toInt() ?? 0,
        likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
        commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
        isLiked: json['is_liked'] as bool? ?? false,
        recipeId: json['recipe_id']?.toString(),
      );

  ReelItem copyWith({bool? isLiked, int? likesCount}) => ReelItem(
        id: id,
        title: title,
        caption: caption,
        chef: chef,
        videoUrl: videoUrl,
        durationSec: durationSec,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount,
        isLiked: isLiked ?? this.isLiked,
        recipeId: recipeId,
      );
}

class ReelComment {
  const ReelComment({
    required this.id,
    required this.body,
    required this.author,
    required this.createdAt,
  });

  final String id;
  final String body;
  final String author;
  final DateTime? createdAt;

  factory ReelComment.fromJson(Map<String, dynamic> json) => ReelComment(
        id: json['id']?.toString() ?? '',
        body: json['body'] as String? ?? '',
        author: json['author'] as String? ?? 'Chefni user',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}

class ReelRepository {
  ReelRepository(this._api);

  final ApiClient _api;

  Future<List<ReelItem>> fetchOfficialReels() async {
    final json = await _api.get('/reels/official');
    return (json['data'] as List)
        .map((e) => ReelItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns the server's authoritative like state and count.
  Future<({bool isLiked, int likesCount})> toggleLike(String id) async {
    final json = await _api.post('/reels/official/$id/like');
    return (
      isLiked: json['is_liked'] as bool? ?? false,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<List<ReelComment>> fetchComments(String reelId) async {
    final json = await _api.get('/reels/official/$reelId/comments');
    return (json['data'] as List)
        .map((e) => ReelComment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns the new comment plus the server's authoritative total count.
  Future<({ReelComment comment, int commentsCount})> postComment(
    String reelId,
    String body,
  ) async {
    final json = await _api.post('/reels/official/$reelId/comments', body: {'body': body});
    return (
      comment: ReelComment.fromJson(json['data'] as Map<String, dynamic>),
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
    );
  }
}
