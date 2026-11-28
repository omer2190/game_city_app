import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_client.dart';
import '../../../core/values/app_colors.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/review_comment_model.dart';
import '../../../data/models/review_reply_model.dart';
import '../../../data/repositories/review_comment_repository.dart';
import '../../../modules/auth/controllers/auth_controller.dart';
import '../../../shared/widgets/safe_cached_avatar.dart';

/// Reviews / comments block for a game, styled after the reference design:
/// rounded purple bubbles with the avatar on the side and compact actions.
class GameCommentsSection extends StatefulWidget {
  const GameCommentsSection({
    super.key,
    required this.game,
    required this.gameId,
  });

  final Game game;
  final String gameId;

  @override
  GameCommentsSectionState createState() => GameCommentsSectionState();
}

class GameCommentsSectionState extends State<GameCommentsSection> {
  final ReviewCommentRepository _repository = ReviewCommentRepository();
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _contentFocusNode = FocusNode();

  final TextEditingController _replyController = TextEditingController();
  final FocusNode _replyFocusNode = FocusNode();

  ReviewComment? _userReview;
  List<ReviewComment> _reviews = [];

  // ── الردود ──────────────────────────────────────────────────────────────
  final Map<String, List<ReviewReply>> _replies = {};
  final Set<String> _loadingReplies = {};
  final Set<String> _expandedReplies = {};
  final Set<String> _likingReviews = {};
  String? _replyingToReviewId;
  String? _replyingToReplyId;
  String? _replyingToName;
  bool _isSubmittingReply = false;

  bool _isLoadingUserReview = true;
  bool _isLoadingReviews = true;
  bool _isSubmitting = false;
  bool _isLoadingMore = false;
  String? _error;

  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;

  int _selectedRating = 0;
  bool _showForm = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _contentController.dispose();
    _contentFocusNode.dispose();
    _replyController.dispose();
    _replyFocusNode.dispose();
    super.dispose();
  }

  // ── Public API ──────────────────────────────────────────────────────────

  /// Opens the rating / comment form. Called from the page action buttons.
  void openReviewForm({bool focusComment = false}) {
    if (!mounted) return;
    setState(() {
      _showForm = true;
      _isEditing = _userReview != null;
      _selectedRating = _userReview?.rating ?? _selectedRating;
      if (_userReview != null) {
        _contentController.text = _userReview!.content ?? '';
      }
    });
    if (focusComment) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _contentFocusNode.requestFocus();
      });
    }
  }

  // ── Data loading ────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    await Future.wait([_loadUserReview(), _loadReviews()]);
  }

  Future<void> _loadUserReview() async {
    if (mounted) {
      setState(() {
        _isLoadingUserReview = true;
        _error = null;
      });
    }
    try {
      final review = await _repository.getUserReview(widget.gameId);
      if (!mounted) return;
      setState(() {
        _userReview = review;
        _isLoadingUserReview = false;
        if (review != null && !_showForm) {
          _selectedRating = review.rating ?? 0;
          _contentController.text = review.content ?? '';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingUserReview = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _loadReviews({int page = 1, bool append = false}) async {
    if (mounted) {
      setState(() {
        _isLoadingReviews = !append;
        _isLoadingMore = append;
        if (!append) _error = null;
      });
    }
    try {
      final response = await _repository.getGameReviews(
        widget.gameId,
        page: page,
        limit: 10,
      );
      if (!mounted) return;
      setState(() {
        _reviews = append
            ? [..._reviews, ...response.reviewComments]
            : response.reviewComments;
        _currentPage = response.page;
        _totalPages = response.totalPages;
        _total = response.total;
        _isLoadingReviews = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingReviews = false;
        _isLoadingMore = false;
        _error = e.toString();
      });
    }
  }

  // ── Review actions ──────────────────────────────────────────────────────

  Future<void> _submitReview() async {
    if (_selectedRating < 1 || _selectedRating > 5) {
      Get.snackbar('تنبيه', 'الرجاء اختيار تقييم من 1 إلى 5 نجوم');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (_userReview != null) {
        final response = await _repository.updateReview(
          _userReview!.id!,
          rating: _selectedRating,
          content: _contentController.text.isNotEmpty
              ? _contentController.text
              : null,
        );
        if (response['success'] == true && response['reviewComment'] != null) {
          setState(() {
            _userReview = ReviewComment.fromJson(response['reviewComment']);
            _showForm = false;
            _isEditing = false;
          });
          Get.snackbar('تم', 'تم تحديث تقييمك بنجاح');
          _loadReviews();
        }
      } else {
        final response = await _repository.createReview(
          gameId: widget.gameId,
          rating: _selectedRating,
          content: _contentController.text.isNotEmpty
              ? _contentController.text
              : null,
        );
        if (response['success'] == true && response['reviewComment'] != null) {
          setState(() {
            _userReview = ReviewComment.fromJson(response['reviewComment']);
            _showForm = false;
            _isEditing = false;
          });
          Get.snackbar('تم', 'تم إرسال تقييمك بنجاح');
          _loadReviews();
        }
      }
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message);
    } catch (_) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حفظ التقييم');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteReview() async {
    if (_userReview == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف التقييم'),
        content: const Text('هل أنت متأكد من حذف تقييمك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await _repository.deleteReview(_userReview!.id!);
      if (response['success'] == true) {
        setState(() {
          _userReview = null;
          _selectedRating = 0;
          _contentController.clear();
          _showForm = false;
          _isEditing = false;
        });
        Get.snackbar('تم', 'تم حذف تقييمك بنجاح');
        _loadReviews();
      }
    } catch (_) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء حذف التقييم');
    }
  }

  void _startEdit() {
    setState(() {
      _selectedRating = _userReview?.rating ?? 0;
      _contentController.text = _userReview?.content ?? '';
      _isEditing = true;
      _showForm = true;
    });
  }

  void _cancelEdit() {
    setState(() {
      _showForm = false;
      _isEditing = false;
      if (_userReview != null) {
        _selectedRating = _userReview!.rating ?? 0;
        _contentController.text = _userReview!.content ?? '';
      } else {
        _selectedRating = 0;
        _contentController.clear();
      }
    });
  }

  void _toggleLike(String reviewId) async {
    if (_likingReviews.contains(reviewId)) return;

    setState(() => _likingReviews.add(reviewId));

    try {
      final response = await _repository.toggleLike(reviewId);
      if (!mounted) return;

      final liked = response['liked'] == true;
      final likesCount = (response['likesCount'] as num?)?.toInt() ?? 0;

      setState(() {
        _reviews = _reviews
            .map(
              (item) => item.id == reviewId
                  ? item.copyWith(userLiked: liked, likesCount: likesCount)
                  : item,
            )
            .toList();
        if (_userReview?.id == reviewId) {
          _userReview = _userReview!.copyWith(
            userLiked: liked,
            likesCount: likesCount,
          );
        }
      });
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message);
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر تحديث الإعجاب');
    } finally {
      if (mounted) setState(() => _likingReviews.remove(reviewId));
    }
  }

  // ── الردود ──────────────────────────────────────────────────────────────

  Future<void> _toggleReplies(ReviewComment review) async {
    final reviewId = review.id;
    if (reviewId == null) return;

    if (_expandedReplies.contains(reviewId)) {
      setState(() => _expandedReplies.remove(reviewId));
      return;
    }

    setState(() => _expandedReplies.add(reviewId));

    if (!_replies.containsKey(reviewId)) {
      await _loadReplies(reviewId);
    }
  }

  Future<void> _loadReplies(String reviewId) async {
    if (_loadingReplies.contains(reviewId)) return;

    setState(() => _loadingReplies.add(reviewId));

    try {
      final replies = await _repository.getReplies(reviewId);
      if (!mounted) return;
      setState(() => _replies[reviewId] = replies);
    } catch (_) {
      if (!mounted) return;
      Get.snackbar('خطأ', 'تعذر تحميل الردود');
    } finally {
      if (mounted) setState(() => _loadingReplies.remove(reviewId));
    }
  }

  void _startReply(ReviewComment review) {
    final reviewId = review.id;
    if (reviewId == null) return;

    setState(() {
      _replyingToReviewId = reviewId;
      _replyingToReplyId = null;
      _replyingToName = _reviewAuthorName(review);
      _expandedReplies.add(reviewId);
    });

    _replyController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _replyFocusNode.requestFocus();
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToReviewId = null;
      _replyingToReplyId = null;
      _replyingToName = null;
    });
    _replyController.clear();
  }

  Future<void> _submitReply() async {
    final reviewId = _replyingToReviewId;
    final content = _replyController.text.trim();

    if (reviewId == null) return;
    if (content.isEmpty) {
      Get.snackbar('تنبيه', 'اكتب نص الرد أولًا');
      return;
    }
    if (_isSubmittingReply) return;

    setState(() => _isSubmittingReply = true);

    try {
      final reply = await _repository.createReply(
        reviewId,
        content: content,
        parentReplyId: _replyingToReplyId,
      );

      if (!mounted) return;

      if (reply != null) {
        setState(() {
          _replies[reviewId] = [...?_replies[reviewId], reply];
          _reviews = _reviews
              .map(
                (item) => item.id == reviewId
                    ? item.copyWith(repliesCount: (item.repliesCount ?? 0) + 1)
                    : item,
              )
              .toList();
          _expandedReplies.add(reviewId);
          _replyingToReviewId = null;
          _replyingToReplyId = null;
          _replyingToName = null;
        });
        _replyController.clear();
        Get.snackbar('تم', 'تم إضافة الرد');
      } else {
        Get.snackbar('خطأ', 'تعذر إضافة الرد');
      }
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message);
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر إضافة الرد');
    } finally {
      if (mounted) setState(() => _isSubmittingReply = false);
    }
  }

  Future<void> _deleteReply(String reviewId, ReviewReply reply) async {
    final replyId = reply.id;
    if (replyId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الرد'),
        content: const Text('هل أنت متأكد من حذف هذا الرد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final deleted = await _repository.deleteReply(replyId);
      if (!mounted) return;

      if (deleted) {
        setState(() {
          _replies[reviewId] = (_replies[reviewId] ?? [])
              .where((item) => item.id != replyId)
              .toList();
          _reviews = _reviews
              .map(
                (item) => item.id == reviewId
                    ? item.copyWith(
                        repliesCount: ((item.repliesCount ?? 1) - 1).clamp(
                          0,
                          1 << 30,
                        ),
                      )
                    : item,
              )
              .toList();
        });
        Get.snackbar('تم', 'تم حذف الرد');
      }
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر حذف الرد');
    }
  }

  String _reviewAuthorName(ReviewComment review) {
    final user = review.userId;
    final fullName = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    if (fullName.isNotEmpty) return fullName;
    final username = user?.userName?.trim() ?? '';
    return username.isNotEmpty ? username : 'مستخدم';
  }

  bool _isMyReview(String? ownerId) {
    if (ownerId == null) return false;
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    return auth?.userModel.value?.id == ownerId;
  }

  // ── UI ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(),
        const SizedBox(height: 14),
        _buildComposer(),
        const SizedBox(height: 16),
        _buildReviewsList(),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        const Text(
          'التعليقات',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (_total > 0) ...[
          const SizedBox(width: 6),
          Text(
            '($_total)',
            style: const TextStyle(color: AppColors.detailsMuted, fontSize: 12),
          ),
        ],
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }

  Widget _buildComposer() {
    if (_isLoadingUserReview) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_showForm) return _buildReviewForm();
    if (_userReview != null) return _buildUserReviewCard();

    return _buildCommentPrompt();
  }

  Widget _buildCommentPrompt() {
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    final user = authController?.userModel.value;

    return GestureDetector(
      onTap: openReviewForm,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.detailsSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
        ),
        child: Row(
          children: [
            SafeCachedAvatar(
              user: user,
              radius: 18,
              backgroundColor: AppColors.detailsPurpleDark,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'أضف تعليقاً...',
                style: TextStyle(color: AppColors.detailsMuted, fontSize: 13),
              ),
            ),
            const Icon(
              Icons.send_rounded,
              size: 18,
              color: AppColors.detailsYellow,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserReviewCard() {
    final review = _userReview!;
    final hasContent =
        review.content != null && review.content!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.detailsSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.detailsPurple.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SafeCachedAvatar(
                user: review.userId,
                radius: 18,
                backgroundColor: AppColors.detailsPurpleDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تقييمك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    _buildStars((review.rating ?? 0).toDouble(), size: 15),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تعديل',
                onPressed: _startEdit,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.detailsMuted,
                ),
              ),
              IconButton(
                tooltip: 'حذف',
                onPressed: _deleteReview,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          if (hasContent) ...[
            const SizedBox(height: 8),
            Text(
              review.content!,
              style: const TextStyle(
                color: AppColors.detailsMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewForm() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.detailsSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.detailsPurple.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _isEditing ? 'تعديل تقييمك' : 'قيّم اللعبة',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _cancelEdit,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.detailsMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Center(
            child: _buildStars(
              _selectedRating.toDouble(),
              size: 34,
              interactive: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            focusNode: _contentFocusNode,
            maxLines: 4,
            minLines: 2,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'اكتب تعليقك (اختياري)...',
              hintStyle: const TextStyle(
                color: AppColors.detailsMuted,
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.backgroundDark.withValues(alpha: 0.55),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _cancelEdit,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.detailsMuted,
                ),
                child: const Text('إلغاء'),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.detailsPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'تحديث' : 'إرسال'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsList() {
    if (_isLoadingReviews) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && _reviews.isEmpty) {
      return Center(
        child: Column(
          children: [
            const Text(
              'حدث خطأ أثناء تحميل التعليقات',
              style: TextStyle(color: AppColors.detailsMuted, fontSize: 13),
            ),
            TextButton(
              onPressed: _loadData,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (_reviews.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.detailsSurface.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.forum_outlined, color: AppColors.detailsMuted, size: 34),
            SizedBox(height: 8),
            Text(
              'لا توجد تعليقات بعد. كن أول من يشارك رأيه!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.detailsMuted, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(
          _reviews.length,
          (index) => _buildReviewItem(_reviews[index], index),
        ),
        if (_currentPage < _totalPages)
          Center(
            child: TextButton.icon(
              onPressed: _isLoadingMore
                  ? null
                  : () => _loadReviews(page: _currentPage + 1, append: true),
              icon: _isLoadingMore
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: AppColors.detailsYellow,
                    ),
              label: const Text(
                'عرض المزيد',
                style: TextStyle(
                  color: AppColors.detailsYellow,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReviewItem(ReviewComment review, int index) {
    final id = review.id ?? 'review_$index';
    final user = review.userId;
    final name = _reviewAuthorName(review);
    final content = review.content?.trim() ?? '';
    final liked = review.userLiked == true;
    final likesCount = review.likesCount ?? 0;
    final repliesCount = review.repliesCount ?? 0;
    final isExpanded = _expandedReplies.contains(id);
    final isLoadingReplies = _loadingReplies.contains(id);
    final replies = _replies[id] ?? const <ReviewReply>[];
    final isReplying = _replyingToReviewId == id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeCachedAvatar(
            user: user,
            radius: 20,
            backgroundColor: AppColors.detailsPurpleDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: AppColors.detailsSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _buildStars(
                            (review.rating ?? 0).toDouble(),
                            size: 13,
                          ),
                        ],
                      ),
                      if (content.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          content,
                          style: const TextStyle(
                            color: AppColors.detailsMuted,
                            fontSize: 13,
                            height: 1.7,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          _formatDate(review.createdAt),
                          style: TextStyle(
                            color: AppColors.detailsMuted.withValues(
                              alpha: 0.75,
                            ),
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildReviewAction(
                      icon: liked
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_alt_outlined,
                      label: likesCount > 0 ? 'أعجبني ($likesCount)' : 'أعجبني',
                      active: liked,
                      onTap: () => _toggleLike(id),
                    ),
                    _buildReviewAction(
                      icon: Icons.reply_rounded,
                      label: 'رد',
                      onTap: () => _startReply(review),
                    ),
                    if (repliesCount > 0 || replies.isNotEmpty || isExpanded)
                      _buildReviewAction(
                        icon: isExpanded
                            ? Icons.expand_less_rounded
                            : Icons.mode_comment_outlined,
                        label: isExpanded
                            ? 'إخفاء الردود'
                            : 'الردود (${replies.isNotEmpty ? replies.length : repliesCount})',
                        onTap: () => _toggleReplies(review),
                      ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.detailsYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Color(0xFF2A1548),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${review.rating ?? 0}',
                            style: const TextStyle(
                              color: Color(0xFF2A1548),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isExpanded) ...[
                  const SizedBox(height: 6),
                  _buildRepliesBlock(id, replies, isLoadingReplies),
                ],
                if (isReplying) ...[
                  const SizedBox(height: 8),
                  _buildReplyComposer(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepliesBlock(
    String reviewId,
    List<ReviewReply> replies,
    bool isLoading,
  ) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 6),
      padding: const EdgeInsetsDirectional.only(start: 12),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: AppColors.detailsPurple.withValues(alpha: 0.45),
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (replies.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'لا توجد ردود بعد',
                style: TextStyle(color: AppColors.detailsMuted, fontSize: 11.5),
              ),
            )
          else
            ...replies.map((reply) => _buildReplyBubble(reviewId, reply)),
        ],
      ),
    );
  }

  Widget _buildReplyBubble(String reviewId, ReviewReply reply) {
    final canDelete = _isMyReview(reply.userId?.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: BoxDecoration(
          color: AppColors.detailsSurface.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SafeCachedAvatar(
                  user: reply.userId,
                  radius: 12,
                  backgroundColor: AppColors.detailsPurpleDark,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    reply.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (canDelete)
                  InkWell(
                    onTap: () => _deleteReply(reviewId, reply),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 15,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
              ],
            ),
            if ((reply.content ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                reply.content!.trim(),
                style: const TextStyle(
                  color: AppColors.detailsMuted,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              _formatDate(reply.createdAt),
              style: TextStyle(
                color: AppColors.detailsMuted.withValues(alpha: 0.65),
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.detailsSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.detailsPurple.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _replyingToName == null
                      ? 'إضافة رد'
                      : 'الرد على ${_replyingToName!}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.detailsMuted,
                    fontSize: 11.5,
                  ),
                ),
              ),
              InkWell(
                onTap: _cancelReply,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.detailsMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _replyController,
            focusNode: _replyFocusNode,
            maxLines: 3,
            minLines: 1,
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: 'اكتب ردك...',
              hintStyle: const TextStyle(
                color: AppColors.detailsMuted,
                fontSize: 12.5,
              ),
              filled: true,
              fillColor: AppColors.backgroundDark.withValues(alpha: 0.55),
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ElevatedButton.icon(
              onPressed: _isSubmittingReply ? null : _submitReply,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.detailsPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: _isSubmittingReply
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 15),
              label: const Text(
                'إرسال',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: active
            ? AppColors.detailsYellow
            : AppColors.detailsMuted,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 30),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 11.5)),
    );
  }

  Widget _buildStars(
    double rating, {
    double size = 16,
    bool interactive = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final value = index + 1;
        final filled = rating >= value;
        final half = !filled && rating >= value - 0.5;

        return GestureDetector(
          onTap: interactive
              ? () => setState(() => _selectedRating = value)
              : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: interactive ? 2 : 0.5),
            child: Icon(
              filled
                  ? Icons.star_rounded
                  : half
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              color: AppColors.detailsYellow,
              size: size,
            ),
          ),
        );
      }),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      return DateFormat('yyyy/M/d').format(DateTime.parse(dateString));
    } catch (_) {
      return '';
    }
  }
}
