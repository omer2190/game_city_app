import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../core/values/app_dimensions.dart';
import '../../../data/models/game_model.dart';

/// Countdown / release-date / platforms strip rendered under a `GameCard` on
/// the coming-soon calendar.
class ComingSoonFooter extends StatelessWidget {
  const ComingSoonFooter({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = context.isDesktop;
    final titleFontSize = AppDimensions.scaledFontSize(context, 11);
    final countdown = _countdown();
    final platforms = game.platforms ?? const <String>[];

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Countdown
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _buildTimeBox(
                    context,
                    countdown['minutes'].toString().padLeft(2, '0'),
                    'دقائق',
                    isDesktop: isDesktop,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _buildTimeBox(
                    context,
                    countdown['hours'].toString().padLeft(2, '0'),
                    'ساعات',
                    isDesktop: isDesktop,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _buildTimeBox(
                    context,
                    countdown['days'].toString().padLeft(2, '0'),
                    'يوماً',
                    isDesktop: isDesktop,
                  ),
                ),
              ),
            ],
          ),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: SizedBox(
              height: isDesktop ? 34 : 30,
              child: Center(
                child: Text(
                  (game.title ?? '').toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: titleFontSize,
                    letterSpacing: 0.5,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),

          // Release date
          Text(
            _releaseLine(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: isDesktop ? 10 : 9,
            ),
          ),

          // Platforms
          if (platforms.isNotEmpty) ...[
            const SizedBox(height: 4),
            SizedBox(
              height: 24,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: platforms
                    .take(isDesktop ? 5 : 3)
                    .map(
                      (p) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          p,
                          style: TextStyle(
                            fontSize: 9,
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeBox(
    BuildContext context,
    String value,
    String label, {
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: isDesktop ? 15 : 13,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onPrimary,
                fontSize: isDesktop ? 9 : 8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Countdown from the release date, falling back to the deal expiry.
  Map<String, int> _countdown() {
    if (game.released != null || game.deal?.expiry == null) {
      return game.countdown;
    }

    try {
      final expiry = DateTime.parse(game.deal!.expiry!);
      final now = DateTime.now();
      if (expiry.isAfter(now)) {
        final difference = expiry.difference(now);
        return {
          'days': difference.inDays,
          'hours': difference.inHours % 24,
          'minutes': difference.inMinutes % 60,
        };
      }
    } catch (_) {}

    return game.countdown;
  }

  String _releaseLine() {
    final raw = game.released ?? game.deal?.expiry;
    if (raw == null) return 'يحدد لاحقاً';

    final date = DateTime.tryParse(raw) ?? DateTime.now();
    return 'تصدر بتاريخ ${_formatDate(date)}';
  }

  /// Arabic formatting when the locale data is loaded (the app initialises it
  /// through `flutter_localizations`), otherwise the default pattern.
  String _formatDate(DateTime date) {
    try {
      return DateFormat('yyyy/MM/dd', 'ar').format(date);
    } catch (_) {
      return DateFormat('yyyy/MM/dd').format(date);
    }
  }
}
