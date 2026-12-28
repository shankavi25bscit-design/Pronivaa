import 'package:flutter/material.dart';

import '../data/learning_module_data.dart';
import '../models/learning_module_lesson.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../widgets/pronoun_learning_cards.dart';
import '../widgets/topic_card.dart';
import 'personal_pronoun_lesson_screen.dart';
import 'possessive_pronoun_lesson_screen.dart';
import 'topic_detail_screen.dart';

/// Interactive Pronoun Learning Module presenting plain-language explanations,
/// clear grammar definitions, and real-life everyday examples.
class PronounLearningModuleScreen extends StatefulWidget {
  const PronounLearningModuleScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<PronounLearningModuleScreen> createState() =>
      _PronounLearningModuleScreenState();
}

class _PronounLearningModuleScreenState
    extends State<PronounLearningModuleScreen> {
  String? _selectedUnitId;

  PronounTopic? _findTopic(String topicId) {
    for (final topic in widget.appState.topics) {
      if (topic.id == topicId) return topic;
    }
    return null;
  }

  void _openTopic(BuildContext context, PronounTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          appState: widget.appState,
          topic: topic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final visibleUnits = _selectedUnitId == null
        ? kLearningModuleUnits
        : kLearningModuleUnits
            .where((u) => u.id == _selectedUnitId)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronoun Learning Module'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Overview Card: What Is a Pronoun?
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  const Color(0xFF4F46E5),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Core Concept',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  kPronounModuleOverviewTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  kPronounModuleOverviewDefinition,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(28),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    kPronounModuleOverviewExplanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withAlpha(240),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Quick Unit Filter Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('All 8 Types'),
                  selected: _selectedUnitId == null,
                  onSelected: (_) => setState(() => _selectedUnitId = null),
                ),
                const SizedBox(width: 8),
                for (final unit in kLearningModuleUnits) ...[
                  ChoiceChip(
                    label: Text(unit.title.replaceAll(' Pronouns', '')),
                    selected: _selectedUnitId == unit.id,
                    onSelected: (_) => setState(() {
                      _selectedUnitId =
                          _selectedUnitId == unit.id ? null : unit.id;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Five Separate Learning Cards (when viewing all types)
          if (_selectedUnitId == null) ...[
            Text(
              'Core Pronoun Learning Cards',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            PersonalPronounLearningCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PersonalPronounLessonScreen(
                      appState: widget.appState,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            PossessivePronounLearningCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PossessivePronounLessonScreen(
                      appState: widget.appState,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ReflexivePronounLearningCard(
              onTap: () {
                final topic = _findTopic('reflexive');
                if (topic != null) _openTopic(context, topic);
              },
            ),
            const SizedBox(height: 12),
            DemonstrativePronounLearningCard(
              onTap: () {
                final topic = _findTopic('demonstrative');
                if (topic != null) _openTopic(context, topic);
              },
            ),
            const SizedBox(height: 12),
            RelativePronounLearningCard(
              onTap: () {
                final topic = _findTopic('relative');
                if (topic != null) _openTopic(context, topic);
              },
            ),
            const SizedBox(height: 22),
            Text(
              'Detailed Definitions & Examples',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
          ],

          // 4. Learning Module Unit Cards
          for (final unit in visibleUnits) ...[
            _LearningUnitCard(
              unit: unit,
              onPracticeTopic: () {
                final topic = _findTopic(unit.topicId);
                if (topic != null) {
                  _openTopic(context, topic);
                }
              },
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _LearningUnitCard extends StatelessWidget {
  const _LearningUnitCard({
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.outlineVariant.withAlpha(140),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  iconForPronounTopic(unit.topicId),
                  color: colorScheme.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  unit.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Definition
          Text(
            'Definition',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit.definition,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),

          // Simple Explanation
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer.withAlpha(110),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Simple Explanation',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  unit.simpleExplanation,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Key Pronouns
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: unit.keyPronouns.map((word) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  word,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Real-Life Examples
          Text(
            'Real-Life Examples',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final ex in unit.examples) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(100),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ex.contextLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ex.highlightedPronoun,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${ex.sentence}"',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ex.explanation,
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
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onPracticeTopic,
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Practice This Topic'),
            ),
          ),
        ],
      ),
    );
  }
}
