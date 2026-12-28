import 'package:flutter/material.dart';

import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

/// Displays bookmarked lessons and difficult topics to revisit.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  void _openTopic(BuildContext context, PronounTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          appState: appState,
          topic: topic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final saved = appState.bookmarkedTopics;
        final difficult = appState.topics.where((t) {
          final started = appState.isTopicStarted(t.id);
          final mastery = appState.masteryForTopic(t.id);
          return started && mastery < 0.7;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved & Difficult Topics'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // 1. Saved / Bookmarked Lessons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bookmarked Lessons',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${saved.length} saved',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (saved.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(130),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No bookmarked lessons yet. Tap the bookmark icon on any lesson to save it here.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final topic in saved) ...[
                  Stack(
                    children: [
                      TopicCard(
                        topic: topic,
                        mastery: appState.masteryForTopic(topic.id),
                        hasAttempts: appState.isTopicStarted(topic.id),
                        onTap: () => _openTopic(context, topic),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          tooltip: 'Remove bookmark',
                          icon: Icon(
                            Icons.bookmark_rounded,
                            color: colorScheme.primary,
                          ),
                          onPressed: () => appState.toggleBookmark(topic.id),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 22),

              // 2. Difficult Topics to Revisit
              Text(
                'Difficult Topics to Revisit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (difficult.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(130),
                    ),
                  ),
                  child: Text(
                    'No struggling topics detected right now. Keep practicing to stay sharp!',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final topic in difficult) ...[
                  TopicCard(
                    topic: topic,
                    mastery: appState.masteryForTopic(topic.id),
                    hasAttempts: true,
                    onTap: () => _openTopic(context, topic),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}
