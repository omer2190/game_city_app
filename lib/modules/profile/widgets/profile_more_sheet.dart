import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import 'build_visitor_general_info_grid.dart';
import 'build_visitor_personal_info_card.dart';
import 'build_visitor_play_now_section.dart';
import 'build_visitor_social_media_card.dart';
import 'general_info_grid.dart';
import 'personal_info_card.dart';
import 'profile_play_now_section.dart';
import 'profile_section_header.dart';
import 'social_media_list_card.dart';
import 'support_friend_invite_card.dart';
import 'team_sheet.dart';

/// Opens the "المزيد" sheet holding everything that is not part of the new
/// profile layout (personal info, invitations, general info, play-now, …).
Future<void> showProfileMoreSheet(
  BuildContext context, {
  required bool isOwner,
  UserModel? user,
}) {
  return Get.bottomSheet(
    ProfileMoreSheet(isOwner: isOwner, user: user),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

class ProfileMoreSheet extends StatelessWidget {
  const ProfileMoreSheet({super.key, required this.isOwner, this.user});

  final bool isOwner;
  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: cs.secondary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 2),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.onSurfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
            child: Row(
              children: [
                Icon(Icons.widgets_rounded, color: cs.primary, size: 22),
                const SizedBox(width: 10),
                Text(
                  'المزيد',
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: isOwner ? _buildOwner(context) : _buildVisitor(context),
            ),
          ),
        ],
      ),
    );
  }

  // ── Owner ────────────────────────────────────────────────────────────────

  Widget _buildOwner(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(() {
      final userMap = auth.user;
      final whoInvitedMe = auth.whoInvitedMe.value;
      final hasJoined = whoInvitedMe != null;
      final joinedCode = whoInvitedMe?.code;
      final friendName = whoInvitedMe?.inviter != null
          ? '${whoInvitedMe!.inviter!.firstName ?? ''} ${whoInvitedMe.inviter!.lastName ?? ''}'
                .trim()
          : '';

      final userInfoList = userMap['generalInfo'] as List? ?? [];
      final filledTypeIds = userInfoList
          .map((info) => info['typeId']?.toString() ?? '')
          .toSet();
      final generalInfoItems = <dynamic>[
        for (final item in userInfoList) {'isFilled': true, 'data': item},
        for (final type in auth.generalInfoTypes)
          if (!filledTypeIds.contains(type['_id']?.toString()))
            {'isFilled': false, 'data': type},
      ];

      final userSocialMedia =
          (userMap['socialMedia'] as List<SocialMediaService>?) ?? [];
      final linkedIds = userSocialMedia
          .map((e) => e.key ?? e.name ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
      final notAddedServices = auth.socialMediaServices
          .where((s) => !linkedIds.contains(s.key ?? s.name))
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProfileSectionHeader(title: 'المعلومات الشخصية'),
          const SizedBox(height: 8),
          PersonalInfoCard(user: userMap),
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'الدعوات'),
          const SizedBox(height: 8),
          SupportFriendInviteCard(
            hasJoined: hasJoined,
            joinedCode: joinedCode,
            friendName: friendName,
            teamCount: auth.myTeam.length,
            isJoining: auth.isJoiningTeam.value,
            isTeamLoading: auth.isTeamLoading.value,
            onJoin: (code) => auth.joinWithInviteCode(code),
            onViewTeam: () => showTeamSheet(context, auth),
          ),
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'حسابات التواصل الاجتماعي'),
          const SizedBox(height: 8),
          SocialMediaListCard(
            socialMedia: userSocialMedia,
            availableServices: notAddedServices,
          ),
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'يلعب الآن'),
          const SizedBox(height: 8),
          ProfilePlayNowSection(
            playNow: auth.userModel.value?.playNow ?? const [],
          ),
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'معلومات عامة'),
          const SizedBox(height: 8),
          GeneralInfoGrid(authController: auth, allItems: generalInfoItems),
          const SizedBox(height: 26),
          _sheetButton(
            context,
            icon: Icons.block_rounded,
            label: 'المحظورين',
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.blockedUsers);
            },
          ),
          const SizedBox(height: 10),
          _sheetButton(
            context,
            icon: Icons.settings_rounded,
            label: 'الإعدادات',
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.settings);
            },
          ),
        ],
      );
    });
  }

  // ── Visitor ──────────────────────────────────────────────────────────────

  Widget _buildVisitor(BuildContext context) {
    final visitor = user;
    if (visitor == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProfileSectionHeader(title: 'المعلومات الشخصية'),
        const SizedBox(height: 8),
        buildVisitorPersonalInfoCard(context, visitor),
        if (visitor.socialMedia != null && visitor.socialMedia!.isNotEmpty) ...[
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'حسابات التواصل الاجتماعي'),
          const SizedBox(height: 8),
          buildVisitorSocialMediaCard(context, visitor),
        ],
        if (visitor.playNow != null && visitor.playNow!.isNotEmpty) ...[
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'يلعب الآن'),
          const SizedBox(height: 8),
          buildVisitorPlayNowSection(context, visitor),
        ],
        if (visitor.generalInfo != null && visitor.generalInfo!.isNotEmpty) ...[
          const SizedBox(height: 22),
          const ProfileSectionHeader(title: 'معلومات عامة'),
          const SizedBox(height: 8),
          buildVisitorGeneralInfoGrid(context, visitor.generalInfo!),
        ],
      ],
    );
  }

  Widget _sheetButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.primary.withOpacity(0.6), width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
