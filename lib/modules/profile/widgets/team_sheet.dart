import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import 'team_list_card.dart';

/// Shows the user's invitation team in a bottom sheet.
Future<void> showTeamSheet(BuildContext context, AuthController auth) {
  final cs = Theme.of(context).colorScheme;

  return Get.bottomSheet(
    Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.group_rounded, color: cs.primary, size: 24),
                const SizedBox(width: 10),
                Text(
                  'فريقي',
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 20,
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(() {
                final team = auth.myTeam;
                if (auth.isTeamLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (team.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.group_off_rounded,
                          size: 56,
                          color: cs.onSurfaceVariant.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا يوجد أعضاء في فريقك بعد',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return TeamListCard(team: team, isLoading: false);
              }),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}
