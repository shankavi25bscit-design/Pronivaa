import 'package:flutter/material.dart';

import '../data/daily_challenges_data.dart';
import '../models/daily_exercise.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Interactive 7-day rotating Daily Pronoun Practice workout pairing grammar
/// fixes, everyday dialogues, and real-world communication prompts.
class DailyPracticeScreen extends StatefulWidget {
  const DailyPracticeScreen({
    super.key,
    required this.appState,
    this.initialSetIndex,
  });

  final AppState appState;
  final int? initialSetIndex;

  @override
  State<DailyPracticeScreen> createState() => _DailyPracticeScreenState();
}

class _DailyPracticeScreenState extends State<DailyPracticeScreen> {
  late int _selectedSetIndex;

  /// Tracks selected multiple-choice option index per exercise ID in this session.
  final Map<String, int> _selectedOptions = {};

  /// Tracks writing responses and sample toggles per exercise ID.
  final Map<String, TextEditingController> _controllers = {};
  final Set<String> _revealedSamples = {};
  final Map<String, int> _challengeAnswers = {};
  int _dailyGoalTarget = 3;

  @override
  void initState() {
    super.initState();
    _selectedSetIndex =
        widget.initialSetIndex ?? widget.appState.todayDailySetIndex;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String exerciseId) {
    return _controllers.putIfAbsent(exerciseId, TextEditingController.new);
  }

  String _dayKeyForIndex(int index) {
    if (index == widget.appState.todayDailySetIndex) {
      return widget.appState.todayDayKey;
    }
    final dayNum = widget.appState.dailyPracticeSets[index].dayNumber;
    return 'extra-day-$dayNum';
  }

  Future<void> _handleOptionTap(
    DailyExercise exercise,
    int optionIndex,
    String dayKey,
  ) async {
    if (_selectedOptions.containsKey(exercise.id)) return;
    final isCorrect = optionIndex == exercise.correctIndex;
    setState(() {
      _selectedOptions[exercise.id] = optionIndex;
    });

    await widget.appState.completeDailyExercise(
      exercise,
      dayKey: dayKey,
      isCorrect: isCorrect,
    );
  }

  Future<void> _handleSaveWritten(
    DailyExercise exercise,
    String dayKey,
  ) async {
    final text = _controllerFor(exercise.id).text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write a short response before saving this exercise.'),
        ),
      );
      return;
    }

    final found =
        widget.appState.detectTargetPronouns(exercise.targetPronouns, text);
    await widget.appState.completeDailyExercise(
      exercise,
      dayKey: dayKey,
      isCorrect: found.isNotEmpty,
      responseNote: text,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          found.isNotEmpty
              ? 'Great communication! Saved with: ${found.join(', ')}.'
              : 'Response saved! Try using a target pronoun next time.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final sets = widget.appState.dailyPracticeSets;
        final currentSet = sets[_selectedSetIndex];
        final dayKey = _dayKeyForIndex(_selectedSetIndex);
        final isToday = _selectedSetIndex == widget.appState.todayDailySetIndex;
        final doneCount =
            widget.appState.completedCountForSet(dayKey, currentSet);
        final totalCount = currentSet.exercises.length;
        final allDone = doneCount >= totalCount;
        final successColor =
            isDark ? PronivaColors.successDark : PronivaColors.successLight;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Practice'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: sets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final set = sets[index];
                    final selected = index == _selectedSetIndex;
                    final setKey = _dayKeyForIndex(index);
                    final setComplete =
                        widget.appState.isDailySetComplete(setKey, set);
                    final isTodayChip =
                        index == widget.appState.todayDailySetIndex;

                    return ChoiceChip(
                      avatar: setComplete
                          ? Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: successColor,
                            )
                          : null,
                      label: Text(
                        isTodayChip
                            ? 'Day ${set.dayNumber} · Today'
                            : 'Day ${set.dayNumber}',
                      ),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedSetIndex = index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: allDone
                      ? (isDark
                          ? PronivaColors.successContainerDark
                          : PronivaColors.successContainerLight)
                      : colorScheme.primaryContainer.withAlpha(155),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: allDone
                                ? successColor.withAlpha(40)
                                : colorScheme.primary.withAlpha(28),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            isToday
                                ? 'Today\'s Focus'
                                : 'Day ${currentSet.dayNumber} Plan',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: allDone
                                  ? successColor
                                  : colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$doneCount/$totalCount done',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color:
                                allDone ? successColor : colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currentSet.themeTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      allDone
                          ? 'Daily goal complete! Come back tomorrow or try another day\'s plan.'
                          : currentSet.focusSummary,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: totalCount > 0 ? doneCount / totalCount : 0,
                        minHeight: 8,
                        backgroundColor: colorScheme.surface.withAlpha(180),
                        color: allDone ? successColor : colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Daily Learning Goals Card
              Builder(
                builder: (context) {
                  final totalCompleted = doneCount + _challengeAnswers.length;
                  final goalProgress = (_dailyGoalTarget > 0)
                      ? (totalCompleted / _dailyGoalTarget).clamp(0.0, 1.0)
                      : 0.0;
                  final goalReached = totalCompleted >= _dailyGoalTarget;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: goalReached
                            ? successColor.withAlpha(140)
                            : colorScheme.outlineVariant.withAlpha(140),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 18,
                              color: goalReached
                                  ? successColor
                                  : colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daily Learning Goals',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$totalCompleted/$_dailyGoalTarget',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: goalReached
                                    ? successColor
                                    : colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: goalProgress,
                            minHeight: 7,
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                            color: goalReached
                                ? successColor
                                : colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Goal: 3'),
                              selected: _dailyGoalTarget == 3,
                              onSelected: (_) =>
                                  setState(() => _dailyGoalTarget = 3),
                            ),
                            ChoiceChip(
                              label: const Text('Goal: 6 (with Challenges)'),
                              selected: _dailyGoalTarget == 6,
                              onSelected: (_) =>
                                  setState(() => _dailyGoalTarget = 6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < currentSet.exercises.length; i++) ...[
                _buildExerciseCard(
                  context,
                  exercise: currentSet.exercises[i],
                  stepNumber: i + 1,
                  dayKey: dayKey,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daily Challenges',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${_challengeAnswers.length}/${kDailyChallengeQuestions.length} done',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final challenge in kDailyChallengeQuestions) ...[
                Builder(
                  builder: (context) {
                    final selected = _challengeAnswers[challenge.id];
                    final isAnswered = selected != null;
                    final isCorrect = selected == challenge.correctIndex;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isAnswered
                              ? (isCorrect ? successColor : colorScheme.error)
                              : colorScheme.outlineVariant.withAlpha(140),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              challenge.badge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            challenge.prompt,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (var oi = 0;
                                  oi < challenge.options.length;
                                  oi++)
                                ChoiceChip(
                                  label: Text(challenge.options[oi]),
                                  selected: selected == oi,
                                  onSelected: isAnswered
                                      ? null
                                      : (_) {
                                          setState(() {
                                            _challengeAnswers[challenge.id] =
                                                oi;
                                          });
                                        },
                                ),
                            ],
                          ),
                          if (isAnswered) ...[
                            const SizedBox(height: 10),
                            FeedbackBanner(
                              isCorrect: isCorrect,
                              title: isCorrect
                                  ? 'Challenge cleared!'
                                  : 'Keep practicing',
                              explanation: challenge.explanation,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildExerciseCard(
    BuildContext context, {
    required DailyExercise exercise,
    required int stepNumber,
    required String dayKey,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final isDone =
        widget.appState.isDailyExerciseCompleted(dayKey, exercise.id);

    final IconData kindIcon;
    switch (exercise.kind) {
      case DailyExerciseKind.fixSentence:
        kindIcon = Icons.build_circle_outlined;
      case DailyExerciseKind.chooseInContext:
        kindIcon = Icons.forum_outlined;
      case DailyExerciseKind.communicationPrompt:
        kindIcon = Icons.edit_note_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDone
              ? successColor.withAlpha(140)
              : colorScheme.outlineVariant.withAlpha(140),
          width: isDone ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDone
                      ? (isDark
                          ? PronivaColors.successContainerDark
                          : PronivaColors.successContainerLight)
                      : colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isDone ? Icons.check_circle_rounded : kindIcon,
                  size: 18,
                  color: isDone
                      ? successColor
                      : colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Exercise $stepNumber · ${exercise.kind.label}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDone ? successColor : colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      exercise.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  exercise.situation,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            exercise.prompt,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          if (exercise.isMultipleChoice)
            _buildMultipleChoiceBody(
              context,
              exercise: exercise,
              dayKey: dayKey,
              isDark: isDark,
            )
          else
            _buildWritingBody(
              context,
              exercise: exercise,
              dayKey: dayKey,
              isDark: isDark,
              isDone: isDone,
            ),
        ],
      ),
    );
  }

  Widget _buildMultipleChoiceBody(
    BuildContext context, {
    required DailyExercise exercise,
    required String dayKey,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedIndex = _selectedOptions[exercise.id];
    final answered = selectedIndex != null;
    final isCorrect = answered && selectedIndex == exercise.correctIndex;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < exercise.options.length; i++) ...[
          Builder(
            builder: (context) {
              final isSelected = selectedIndex == i;
              final isRightOption = i == exercise.correctIndex;
              Color borderColor = colorScheme.outlineVariant;
              Color bgColor = colorScheme.surfaceContainerLowest;
              IconData? icon;
              Color? iconColor;

              if (answered) {
                if (isRightOption) {
                  borderColor = successColor;
                  bgColor = isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight;
                  icon = Icons.check_circle_rounded;
                  iconColor = successColor;
                } else if (isSelected) {
                  borderColor = colorScheme.error;
                  bgColor = colorScheme.errorContainer;
                  icon = Icons.cancel_rounded;
                  iconColor = colorScheme.error;
                }
              }

              return Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: answered
                      ? null
                      : () => _handleOptionTap(exercise, i, dayKey),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: borderColor,
                        width: answered && (isRightOption || isSelected)
                            ? 1.8
                            : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            exercise.options[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: iconColor, size: 20),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
        if (answered) ...[
          const SizedBox(height: 6),
          FeedbackBanner(
            isCorrect: isCorrect,
            title: isCorrect ? 'Spot on!' : 'Quick grammar tip:',
            explanation: '${exercise.explanation}\n\n${exercise.communicationTip}',
          ),
        ],
      ],
    );
  }

  Widget _buildWritingBody(
    BuildContext context, {
    required DailyExercise exercise,
    required String dayKey,
    required bool isDark,
    required bool isDone,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = _controllerFor(exercise.id);
    final found = widget.appState
        .detectTargetPronouns(exercise.targetPronouns, controller.text);
    final showSample = _revealedSamples.contains(exercise.id);
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: exercise.targetPronouns.map((word) {
            final used = found.contains(word);
            return Chip(
              avatar: used
                  ? Icon(Icons.check_rounded, size: 15, color: successColor)
                  : null,
              label: Text(word),
              visualDensity: VisualDensity.compact,
              backgroundColor: used
                  ? (isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight)
                  : colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          onChanged: (_) => setState(() {}),
          minLines: 2,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Write 1–2 natural sentences here...',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                found.isEmpty
                    ? 'Aim to include at least one highlighted pronoun.'
                    : 'Used: ${found.join(', ')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: found.isEmpty
                      ? colorScheme.onSurfaceVariant
                      : successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  if (showSample) {
                    _revealedSamples.remove(exercise.id);
                  } else {
                    _revealedSamples.add(exercise.id);
                  }
                });
              },
              child: Text(showSample ? 'Hide sample' : 'Sample'),
            ),
          ],
        ),
        if (showSample) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer.withAlpha(140),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sample: "${exercise.sampleAnswer}"',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.communicationTip,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _handleSaveWritten(exercise, dayKey),
            icon: Icon(
              isDone ? Icons.check_rounded : Icons.bookmark_added_outlined,
            ),
            label: Text(
              isDone ? 'Save Another Response' : 'Complete Exercise',
            ),
          ),
        ),
      ],
    );
  }
}
