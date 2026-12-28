import 'package:flutter/material.dart';

import '../models/conversation_lesson.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Interactive chat-style lesson that walks learners through natural pronoun
/// usage in a real-life conversation, with line-by-line notes and a reply check.
class ConversationDetailScreen extends StatefulWidget {
  const ConversationDetailScreen({
    super.key,
    required this.appState,
    required this.lesson,
  });

  final AppState appState;
  final ConversationLesson lesson;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  bool _stepByStepMode = false;
  int _visibleCount = 1;
  bool _showPronounNotes = true;
  int? _selectedReplyIndex;

  int get _effectiveLineCount {
    final total = widget.lesson.lines.length;
    if (!_stepByStepMode) return total;
    return _visibleCount.clamp(1, total);
  }

  bool get _allLinesRevealed =>
      _effectiveLineCount >= widget.lesson.lines.length;

  void _toggleStepMode(bool enabled) {
    setState(() {
      _stepByStepMode = enabled;
      if (enabled) {
        _visibleCount = 1;
      }
    });
  }

  void _revealNextLine() {
    setState(() {
      if (_visibleCount < widget.lesson.lines.length) {
        _visibleCount++;
      }
    });
  }

  Future<void> _selectReply(int index) async {
    if (_selectedReplyIndex != null) return;
    final isCorrect = index == widget.lesson.replyChallenge.correctIndex;
    setState(() {
      _selectedReplyIndex = index;
    });
    await widget.appState.completeConversation(
      widget.lesson,
      isCorrect: isCorrect,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final lesson = widget.lesson;
    final visibleLines = lesson.lines.take(_effectiveLineCount).toList();
    final isCompleted = widget.appState.isConversationCompleted(lesson.id);
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            tooltip: _showPronounNotes
                ? 'Hide pronoun notes'
                : 'Show pronoun notes',
            icon: Icon(
              _showPronounNotes
                  ? Icons.comment_rounded
                  : Icons.comments_disabled_outlined,
            ),
            onPressed: () {
              setState(() => _showPronounNotes = !_showPronounNotes);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha(155),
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
                        color: colorScheme.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        lesson.setting,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isCompleted)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: successColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Practiced',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: successColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  lesson.summary,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: lesson.pronounTypes.map((type) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withAlpha(210),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$type pronouns',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Full Dialogue'),
                selected: !_stepByStepMode,
                onSelected: (_) => _toggleStepMode(false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Step by Step'),
                selected: _stepByStepMode,
                onSelected: (_) => _toggleStepMode(true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < visibleLines.length; i++) ...[
            _DialogueBubble(
              line: visibleLines[i],
              showNote: _showPronounNotes,
            ),
            const SizedBox(height: 12),
          ],
          if (_stepByStepMode && !_allLinesRevealed) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _revealNextLine,
                icon: const Icon(Icons.arrow_downward_rounded),
                label: Text(
                  'Next Line ($_effectiveLineCount/${lesson.lines.length})',
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_allLinesRevealed) ...[
            const SizedBox(height: 8),
            _ReplyChallengeCard(
              challenge: lesson.replyChallenge,
              selectedIndex: _selectedReplyIndex,
              isDark: isDark,
              onSelect: _selectReply,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? PronivaColors.hintContainerDark
                    : PronivaColors.hintContainerLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.record_voice_over_outlined,
                    size: 20,
                    color: isDark
                        ? PronivaColors.hintDark
                        : PronivaColors.hintLight,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Natural Speaking Tip',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isDark
                                ? PronivaColors.hintDark
                                : PronivaColors.hintLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lesson.naturalTip,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    required this.line,
    required this.showNote,
  });

  final DialogueLine line;
  final bool showNote;

  /// Highlights exact whole-word pronouns inside [text], longest phrase first.
  List<TextSpan> _buildHighlightedSpans(
    BuildContext context,
    String text,
    List<String> targets,
  ) {
    if (targets.isEmpty) return [TextSpan(text: text)];

    final colorScheme = Theme.of(context).colorScheme;
    final unique = {
      for (final t in targets) t.trim().toLowerCase(),
    }.where((t) => t.isNotEmpty).toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    if (unique.isEmpty) return [TextSpan(text: text)];

    final pattern = RegExp(
      '\\b(${unique.map(RegExp.escape).join('|')})\\b',
      caseSensitive: false,
    );

    final spans = <TextSpan>[];
    var cursor = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: TextStyle(
            color: line.isRightAligned
                ? colorScheme.onPrimaryContainer
                : colorScheme.primary,
            backgroundColor: line.isRightAligned
                ? colorScheme.onPrimary.withAlpha(185)
                : colorScheme.primaryContainer.withAlpha(190),
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final alignRight = line.isRightAligned;

    final bubbleColor =
        alignRight ? colorScheme.primary : colorScheme.surface;
    final textColor =
        alignRight ? colorScheme.onPrimary : colorScheme.onSurface;
    final speakerColor =
        alignRight ? colorScheme.primary : colorScheme.onSurfaceVariant;

    final avatar = CircleAvatar(
      radius: 16,
      backgroundColor: alignRight
          ? colorScheme.primaryContainer
          : colorScheme.secondaryContainer,
      child: Text(
        line.speaker.isNotEmpty ? line.speaker[0].toUpperCase() : '?',
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: alignRight
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSecondaryContainer,
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment:
          alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!alignRight) ...[avatar, const SizedBox(width: 8)],
        Flexible(
          child: Column(
            crossAxisAlignment:
                alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  line.speaker,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: speakerColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(alignRight ? 18 : 4),
                    bottomRight: Radius.circular(alignRight ? 4 : 18),
                  ),
                  border: alignRight
                      ? null
                      : Border.all(
                          color: colorScheme.outlineVariant.withAlpha(140),
                        ),
                ),
                child: Text.rich(
                  TextSpan(
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: textColor,
                      height: 1.4,
                    ),
                    children: _buildHighlightedSpans(
                      context,
                      line.text,
                      line.highlightedPronouns,
                    ),
                  ),
                ),
              ),
              if (showNote && line.pronounNote.isNotEmpty) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    line.pronounNote,
                    textAlign: alignRight ? TextAlign.right : TextAlign.left,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (alignRight) ...[const SizedBox(width: 8), avatar],
      ],
    );
  }
}

class _ReplyChallengeCard extends StatelessWidget {
  const _ReplyChallengeCard({
    required this.challenge,
    required this.selectedIndex,
    required this.isDark,
    required this.onSelect,
  });

  final ConversationReplyChallenge challenge;
  final int? selectedIndex;
  final bool isDark;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final answered = selectedIndex != null;
    final isCorrect = answered && selectedIndex == challenge.correctIndex;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Your Turn to Reply',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            challenge.prompt,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < challenge.options.length; i++) ...[
            Builder(
              builder: (context) {
                final isSelected = selectedIndex == i;
                final isRightOption = i == challenge.correctIndex;
                Color bgColor = colorScheme.surfaceContainerLowest;
                Color borderColor = colorScheme.outlineVariant;
                IconData? icon;
                Color? iconColor;

                if (answered) {
                  if (isRightOption) {
                    bgColor = isDark
                        ? PronivaColors.successContainerDark
                        : PronivaColors.successContainerLight;
                    borderColor = successColor;
                    icon = Icons.check_circle_rounded;
                    iconColor = successColor;
                  } else if (isSelected) {
                    bgColor = colorScheme.errorContainer;
                    borderColor = colorScheme.error;
                    icon = Icons.cancel_rounded;
                    iconColor = colorScheme.error;
                  }
                }

                return Material(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: answered ? null : () => onSelect(i),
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
                              challenge.options[i],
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
              title: isCorrect
                  ? 'Sounds very natural!'
                  : 'Good try — here is the natural choice:',
              explanation: challenge.explanation,
            ),
          ],
        ],
      ),
    );
  }
}
