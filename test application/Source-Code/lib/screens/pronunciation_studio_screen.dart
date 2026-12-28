import 'package:flutter/material.dart';

import '../data/pronunciation_studio_data.dart';
import '../services/pronunciation_service.dart';
import '../widgets/responsive_layout.dart';

/// Pronunciation Audio & Communication Studio where users hear pronoun words
/// and polished example sentences spoken aloud.
class PronunciationStudioScreen extends StatefulWidget {
  const PronunciationStudioScreen({super.key});

  @override
  State<PronunciationStudioScreen> createState() =>
      _PronunciationStudioScreenState();
}

class _PronunciationStudioScreenState extends State<PronunciationStudioScreen> {
  String? _activePlayingId;

  Future<void> _speakItem(String id, String text) async {
    setState(() => _activePlayingId = id);
    await PronunciationService.speak(text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Speaking: "$text"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    PronunciationService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronunciation & Audio Studio'),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary,
                    const Color(0xFF0891B2),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.record_voice_over_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Speak With Confidence',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Listen to clear pronoun pronunciation and polished example sentences to elevate your grammar and communication skills.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withAlpha(235),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final entry in kPronunciationEntries) ...[
              Builder(
                builder: (context) {
                  final playingWord = _activePlayingId == '${entry.id}-word';
                  final playingSentence =
                      _activePlayingId == '${entry.id}-sentence';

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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.word,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${entry.phonetic} · ${entry.category}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => _speakItem(
                                '${entry.id}-word',
                                entry.word.replaceAll(' / ', ', '),
                              ),
                              icon: Icon(
                                playingWord
                                    ? Icons.graphic_eq_rounded
                                    : Icons.volume_up_rounded,
                                size: 18,
                              ),
                              label: const Text('Listen'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '"${entry.exampleSentence}"',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                entry.communicationTip,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () => _speakItem(
                                    '${entry.id}-sentence',
                                    entry.exampleSentence,
                                  ),
                                  icon: Icon(
                                    playingSentence
                                        ? Icons.graphic_eq_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Hear Example Sentence'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
