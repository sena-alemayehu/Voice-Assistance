import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/widgets/vocax_card.dart';

/// A card showing what the user said or what Vocax replied.
class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.label,
    required this.text,
    required this.icon,
    this.accent = false,
  });

  final String label;
  final String text;
  final IconData icon;

  /// Highlights Vocax's own reply with the brand colour.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor =
        accent ? AppColors.electricBlue : AppTheme.mutedText(context);

    return VocaxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: labelColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(
            text,
            style: theme.textTheme.titleMedium?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// A card explaining a problem, with optional buttons to fix it.
class ProblemCard extends StatelessWidget {
  const ProblemCard({
    super.key,
    required this.message,
    this.actions = const [],
  });

  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return VocaxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: errorColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                ),
              ),
            ],
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

/// A small, quiet note (for example "no voice installed").
class NoticeLine extends StatelessWidget {
  const NoticeLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.mutedText(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.volume_off_rounded, size: 18, color: muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: muted, height: 1.4),
          ),
        ),
      ],
    );
  }
}
