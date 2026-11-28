import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../data/models/user_model.dart';
import '../profile_section_header.dart';
import 'social_platform_icons.dart';

/// "حساباتي" section: a two-column list of the user's linked social accounts.
///
/// Tapping a row copies the stored handle/link.
class MyAccountsSection extends StatelessWidget {
  const MyAccountsSection({
    super.key,
    required this.accounts,
    this.onEdit,
    this.title = 'حساباتي',
    this.emptyLabel = 'لم تتم إضافة أي حساب تواصل اجتماعي بعد',
    this.showEdit = true,
  });

  final List<SocialMediaService> accounts;
  final VoidCallback? onEdit;
  final String title;
  final String emptyLabel;
  final bool showEdit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(
          title: title,
          onEdit: showEdit ? onEdit : null,
          editTooltip: 'إدارة الحسابات',
        ),
        const SizedBox(height: 6),
        if (accounts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              emptyLabel,
              style: TextStyle(
                color: cs.onSurfaceVariant.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final itemWidth = (constraints.maxWidth - gap) / 2;

              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: accounts
                    .map(
                      (account) => SizedBox(
                        width: itemWidth,
                        child: _AccountTile(account: account),
                      ),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account});

  final SocialMediaService account;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final handle = SocialPlatformIcons.displayValue(account.value);
    final icon = SocialPlatformIcons.iconFor(account.key, name: account.name);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: account.value == null || account.value!.isEmpty
            ? null
            : () => _copy(context, handle),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 20, color: cs.onSurface.withOpacity(0.85)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  handle.isEmpty ? (account.name ?? '') : handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, String handle) async {
    final value = account.value ?? '';
    try {
      await Clipboard.setData(ClipboardData(text: value));
      Get.snackbar(
        'تم النسخ',
        'تم نسخ ${account.name ?? handle} إلى الحافظة',
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (_) {
      Get.snackbar(
        'خطأ',
        'فشل نسخ الرابط، حاول مرة أخرى',
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    }
  }
}
