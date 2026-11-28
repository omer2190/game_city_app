import 'package:flutter/material.dart';

/// The two counters under the XP bar (messages / play hours).
///
/// Items without a real value are omitted, and the whole row collapses when
/// nothing is available.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    this.messagesCount,
    this.playHours,
    this.messagesLabel = 'رسالة',
    this.playHoursLabel = 'ساعة لعب',
    this.onSurface = false,
  });

  final int? messagesCount;
  final double? playHours;
  final String messagesLabel;
  final String playHoursLabel;
  final bool onSurface;

  bool get _isEmpty => messagesCount == null && playHours == null;

  @override
  Widget build(BuildContext context) {
    if (_isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final items = <Widget>[];

    if (messagesCount != null) {
      items.add(
        _StatItem(
          icon: Icons.forum_outlined,
          value: formatCount(messagesCount!),
          label: messagesLabel,
          colorScheme: cs,
          onSurface: onSurface,
        ),
      );
    }
    if (playHours != null) {
      items.add(
        _StatItem(
          icon: Icons.schedule_rounded,
          value: formatHours(playHours!),
          label: playHoursLabel,
          colorScheme: cs,
          onSurface: onSurface,
        ),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(
          Container(
            width: 1,
            height: 34,
            color: onSurface
                ? cs.onSurfaceVariant.withOpacity(0.25)
                : Colors.white.withOpacity(0.2),
          ),
        );
      }
      children.add(Expanded(child: items[i]));
    }

    return Row(children: children);
  }

  /// Groups thousands: `12345` → `12,345`.
  static String formatCount(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  /// Whole hours render without decimals, otherwise one decimal digit.
  static String formatHours(double hours) {
    if (hours == hours.roundToDouble()) return formatCount(hours.round());
    return hours.toStringAsFixed(1);
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.colorScheme,
    required this.onSurface,
  });

  final IconData icon;
  final String value;
  final String label;
  final ColorScheme colorScheme;
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    final valueColor = onSurface ? colorScheme.onSurface : Colors.white;
    final labelColor = onSurface
        ? colorScheme.onSurfaceVariant
        : Colors.white.withOpacity(0.65);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
      ],
    );
  }
}
