import '../../core/network/api_client.dart';
import '../../core/values/api_constants.dart';
import '../models/review_comment_model.dart';
import '../models/review_reply_model.dart';

class ReviewCommentRepository {
  final ApiClient _apiClient = ApiClient();

  /// إنشاء تقييم جديد للعبة
  /// [gameId] - معرف اللعبة
  /// [rating] - التقييم من 1 إلى 5
  /// [content] - تعليق اختياري
  Future<Map<String, dynamic>> createReview({
    required String gameId,
    required int rating,
    String? content,
  }) async {
    final body = <String, dynamic>{'gameId': gameId, 'rating': rating};
    if (content != null && content.isNotEmpty) {
      body['content'] = content;
    }
    final response = await _apiClient.post(
      ApiConstants.reviewComments,
      body: body,
    );
    return response as Map<String, dynamic>;
  }

  /// جلب جميع تقييمات لعبة معينة
  Future<ReviewCommentsResponse> getGameReviews(
    String gameId, {
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse(ApiConstants.gameReviews(gameId)).replace(
      queryParameters: {'page': page.toString(), 'limit': limit.toString()},
    );
    final response = await _apiClient.get(uri.toString());
    if (response is Map<String, dynamic> && response['success'] == true) {
      return ReviewCommentsResponse.fromJson(response);
    }
    return ReviewCommentsResponse(
      reviewComments: [],
      page: 1,
      totalPages: 1,
      total: 0,
    );
  }

  /// جلب تقييم المستخدم الحالي للعبة معينة
  /// يرجع null إذا لم يقيم المستخدم اللعبة بعد
  Future<ReviewComment?> getUserReview(String gameId) async {
    try {
      final response = await _apiClient.get(ApiConstants.userReview(gameId));
      if (response is Map<String, dynamic> && response['success'] == true) {
        if (response['reviewComment'] == null) return null;
        return ReviewComment.fromJson(response['reviewComment']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// تحديث تقييم (تغيير النجوم و/أو التعليق)
  Future<Map<String, dynamic>> updateReview(
    String reviewId, {
    int? rating,
    String? content,
  }) async {
    final body = <String, dynamic>{};
    if (rating != null) body['rating'] = rating;
    if (content != null) body['content'] = content;
    final response = await _apiClient.put(
      ApiConstants.reviewById(reviewId),
      body: body,
    );
    return response as Map<String, dynamic>;
  }

  /// حذف تقييم
  Future<Map<String, dynamic>> deleteReview(String reviewId) async {
    final response = await _apiClient.delete(ApiConstants.reviewById(reviewId));
    return response as Map<String, dynamic>;
  }

  // ── الإعجابات ───────────────────────────────────────────────────────────

  /// تبديل الإعجاب بتقييم
  /// يرجع { success, liked, likesCount }
  Future<Map<String, dynamic>> toggleLike(String reviewId) async {
    final response = await _apiClient.post(ApiConstants.reviewLike(reviewId));
    return response as Map<String, dynamic>;
  }

  // ── الردود ──────────────────────────────────────────────────────────────

  /// جلب ردود تقييم معيّن
  Future<List<ReviewReply>> getReplies(String reviewId) async {
    final response = await _apiClient.get(ApiConstants.reviewReplies(reviewId));
    if (response is Map<String, dynamic> && response['success'] == true) {
      final list = response['replies'];
      if (list is List) {
        return list
            .whereType<Map>()
            .map((e) => ReviewReply.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  /// إضافة رد على تقييم (مع دعم الرد المتداخل)
  Future<ReviewReply?> createReply(
    String reviewId, {
    required String content,
    String? parentReplyId,
  }) async {
    final body = <String, dynamic>{'content': content};
    if (parentReplyId != null && parentReplyId.isNotEmpty) {
      body['parentReplyId'] = parentReplyId;
    }
    final response = await _apiClient.post(
      ApiConstants.reviewReplies(reviewId),
      body: body,
    );
    if (response is Map<String, dynamic> &&
        response['success'] == true &&
        response['reply'] is Map) {
      return ReviewReply.fromJson(
        Map<String, dynamic>.from(response['reply'] as Map),
      );
    }
    return null;
  }

  /// حذف رد
  Future<bool> deleteReply(String replyId) async {
    final response = await _apiClient.delete(
      ApiConstants.reviewReplyById(replyId),
    );
    return response is Map<String, dynamic> && response['success'] == true;
  }
}
