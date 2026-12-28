import 'package:flutter/material.dart';

import '../data/situation_conversations_data.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Real-life conversation practice organized by School, Home, Workplace,
/// and Social situations with interactive reply challenges.
class SituationConversationsScreen extends StatefulWidget {
  const SituationConversationsScreen({super.key});

  @override
  State<SituationConversationsScreen> createState() =>
      _SituationConversationsScreenState();
}

class _SituationConversationsScreenState
    extends State<SituationConversationsScreen> {
  SituationKind? _selectedSituation;
  final Map<String, int> _selectedReplies = {};

  IconData _iconForSituation(SituationKind kind) {
    switch (kind) {
      case SituationKind.school:
        return Icons.school_rounded;
      case SituationKind.home:
        return Icons.home_rounded;
      case SituationKind.workplace:
        return Icons.work_rounded;
      case SituationKind.social:
        return Icons.groups_rounded;
    }
  }

  Color _colorForSituation(SituationKind kind) {
    switch (kind) {
      case SituationKind.school:
        return const Color(0xFF2563EB);
      case SituationKind.home:
        return const Color(0xFF059669);
      case SituationKind.workplace:
        return const Color(0xFF7C3AED);
      case SituationKind.social:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final items = _selectedSituation == null
        ? kSituationConversations
        : kSituationConversations
            .where((c) => c.situation == _selectedSituation)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Life Conversations'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('All Situations'),
                  selected: _selectedSituation == null,
                  onSelected: (_) => setState(() => _selectedSituation = null),
                ),
                const SizedBox(width: 8),
                for (final kind in SituationKind.values) ...[
                  ChoiceChip(
                    label: Text(kind.label),
                    selected: _selectedSituation == kind,
                    onSelected: (_) => setState(() {
                      _selectedSituation =
                          _selectedSituation == kind ? null : kind;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final item = items[index];
                final accent = _colorForSituation(item.situation);
                final selectedReply = _selectedReplies[item.id];
                final isAnswered = selectedReply != null;
                final isCorrect =
                    selectedReply == item.replyChallenge.correctIndex;

                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: accent.withAlpha(isDark ? 110 : 75),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 55 : 26),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconForSituation(item.situation),
                              color: accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${item.situation.label} · ${item.setting}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (final line in item.lines) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: line.isRightAligned
                                ? colorScheme.primaryContainer.withAlpha(120)
                                : colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.speaker,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                line.text,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                line.pronounNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        'Your Turn: ${item.replyChallenge.prompt}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (var oi = 0;
                          oi < item.replyChallenge.options.length;
                          oi++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: isAnswered
                                  ? null
                                  : () {
                                      setState(() {
                                        _selectedReplies[item.id] = oi;
                                      });
                                    },
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                side: BorderSide(
                                  color: isAnswered &&
                                          oi == item.replyChallenge.correctIndex
                                      ? (isDark
                                          ? PronivaColors.successDark
                                          : PronivaColors.successLight)
                                      : colorScheme.outlineVariant,
                                ),
                              ),
                              child: Text(item.replyChallenge.options[oi]),
                            ),
                          ),
                        ),
                      ],
                      if (isAnswered) ...[
                        const SizedBox(height: 6),
                        FeedbackBanner(
                          isCorrect: isCorrect,
                          title: isCorrect
                              ? 'Natural reply!'
                              : 'Better choice available',
                          explanation: item.replyChallenge.explanation,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
