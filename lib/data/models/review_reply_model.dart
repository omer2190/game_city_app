import 'user_model.dart';

/// ردّ على تقييم لعبة.
///
/// يدعم الردود المتداخلة عبر [parentReplyId].
class ReviewReply {
  final String? id;
  final UserModel? userId;
  final String? reviewId;
  final String? parentReplyId;
  final String? content;
  final String? createdAt;
  final String? updatedAt;

  const ReviewReply({
    this.id,
    this.userId,
    this.reviewId,
    this.parentReplyId,
    this.content,
    this.createdAt,
    this.updatedAt,
  });

  factory ReviewReply.fromJson(Map<String, dynamic> json) {
    return ReviewReply(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] is Map<String, dynamic>
          ? UserModel.fromJson(json['userId'])
          : null,
      reviewId: json['reviewId']?.toString(),
      parentReplyId: json['parentReplyId']?.toString(),
      content: json['content'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  String get authorName {
    final full = '${userId?.firstName ?? ''} ${userId?.lastName ?? ''}'.trim();
    if (full.isNotEmpty) return full;
    final username = userId?.userName?.trim() ?? '';
    return username.isNotEmpty ? username : 'مستخدم';
  }
}
