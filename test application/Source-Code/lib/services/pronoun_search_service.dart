import '../data/advanced_mode_data.dart';
import '../data/beginner_mode_data.dart';
import '../data/daily_challenges_data.dart';
import '../data/fill_in_blank_data.dart';
import '../data/learning_module_data.dart';
import '../models/pronoun_topic.dart';

enum SearchResultKind {
  category('Categories'),
  lesson('Lessons'),
  example('Examples'),
  question('Questions');

  const SearchResultKind(this.label);

  final String label;
}

class PronounSearchResult {
  const PronounSearchResult({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.topic,
  });

  final String id;
  final SearchResultKind kind;
  final String title;
  final String subtitle;
  final String badge;
  final PronounTopic? topic;
}

/// Offline search engine indexing pronoun categories, grammar lessons,
/// real-life examples, and practice questions.
class PronounSearchService {
  const PronounSearchService._();

  static List<PronounSearchResult> search({
    required String query,
    required List<PronounTopic> topics,
    SearchResultKind? filterKind,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final results = <PronounSearchResult>[];

    // 1. Pronoun Categories & Topics
    if (filterKind == null || filterKind == SearchResultKind.category) {
      for (final topic in topics) {
        final matches = topic.title.toLowerCase().contains(normalized) ||
            topic.subtitle.toLowerCase().contains(normalized) ||
            topic.category.label.toLowerCase().contains(normalized) ||
            topic.commonPronouns.any((w) => w.toLowerCase().contains(normalized));
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'cat-${topic.id}',
              kind: SearchResultKind.category,
              title: topic.title,
              subtitle:
                  '${topic.category.label} · ${topic.commonPronouns.take(4).join(', ')}',
              badge: 'Category',
              topic: topic,
            ),
          );
        }
      }
    }

    // 2. Grammar Lessons (Module units, Beginner & Advanced lessons)
    if (filterKind == null || filterKind == SearchResultKind.lesson) {
      for (final unit in kLearningModuleUnits) {
        final matches = unit.title.toLowerCase().contains(normalized) ||
            unit.definition.toLowerCase().contains(normalized) ||
            unit.simpleExplanation.toLowerCase().contains(normalized);
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'les-${unit.id}',
              kind: SearchResultKind.lesson,
              title: '${unit.title} — Definition & Rules',
              subtitle: unit.simpleExplanation,
              badge: 'Lesson',
              topic: _findTopic(topics, unit.topicId),
            ),
          );
        }
      }

      for (final beg in kBeginnerLessons) {
        final matches = beg.title.toLowerCase().contains(normalized) ||
            beg.simpleRule.toLowerCase().contains(normalized) ||
            beg.pronounUsed.toLowerCase().contains(normalized);
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'beg-${beg.id}',
              kind: SearchResultKind.lesson,
              title: 'Beginner: ${beg.title}',
              subtitle: beg.simpleRule,
              badge: 'Lesson',
            ),
          );
        }
      }

      for (final adv in kAdvancedLessons) {
        final matches = adv.title.toLowerCase().contains(normalized) ||
            adv.ruleSummary.toLowerCase().contains(normalized) ||
            adv.highlightedPronoun.toLowerCase().contains(normalized);
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'adv-${adv.id}',
              kind: SearchResultKind.lesson,
              title: 'Advanced: ${adv.title}',
              subtitle: adv.ruleSummary,
              badge: 'Lesson',
            ),
          );
        }
      }
    }

    // 3. Examples
    if (filterKind == null || filterKind == SearchResultKind.example) {
      for (final topic in topics) {
        for (var i = 0; i < topic.examples.length; i++) {
          final ex = topic.examples[i];
          final matches = ex.sentence.toLowerCase().contains(normalized) ||
              ex.situation.toLowerCase().contains(normalized) ||
              ex.highlightedPronoun.toLowerCase().contains(normalized) ||
              ex.tip.toLowerCase().contains(normalized);
          if (matches) {
            results.add(
              PronounSearchResult(
                id: 'ex-${topic.id}-$i',
                kind: SearchResultKind.example,
                title: '"${ex.sentence}"',
                subtitle: '${ex.situation} · ${ex.tip}',
                badge: 'Example',
                topic: topic,
              ),
            );
          }
        }
      }
    }

    // 4. Practice Questions
    if (filterKind == null || filterKind == SearchResultKind.question) {
      for (final topic in topics) {
        for (final q in topic.questions) {
          final matches = q.prompt.toLowerCase().contains(normalized) ||
              q.explanation.toLowerCase().contains(normalized) ||
              q.options.any((o) => o.toLowerCase().contains(normalized));
          if (matches) {
            results.add(
              PronounSearchResult(
                id: 'q-${q.id}',
                kind: SearchResultKind.question,
                title: q.prompt,
                subtitle: '${topic.title} · Answer: ${q.options[q.correctIndex]}',
                badge: 'Question',
                topic: topic,
              ),
            );
          }
        }
      }

      for (final fib in kFillInBlankItems) {
        final full = '${fib.beforeBlank}${fib.correctPronoun}${fib.afterBlank}';
        final matches = full.toLowerCase().contains(normalized) ||
            fib.categoryLabel.toLowerCase().contains(normalized) ||
            fib.correctPronoun.toLowerCase().contains(normalized);
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'fib-${fib.id}',
              kind: SearchResultKind.question,
              title: '${fib.beforeBlank}___${fib.afterBlank}',
              subtitle:
                  'Fill in the Blank (${fib.categoryLabel}) · Answer: ${fib.correctPronoun}',
              badge: 'Question',
            ),
          );
        }
      }

      for (final dc in kDailyChallengeQuestions) {
        final matches = dc.prompt.toLowerCase().contains(normalized) ||
            dc.options.any((o) => o.toLowerCase().contains(normalized));
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'dc-${dc.id}',
              kind: SearchResultKind.question,
              title: dc.prompt,
              subtitle: '${dc.badge} · Answer: ${dc.options[dc.correctIndex]}',
              badge: 'Question',
            ),
          );
        }
      }

      for (final advQ in kAdvancedExercises) {
        final matches = advQ.prompt.toLowerCase().contains(normalized) ||
            advQ.options.any((o) => o.toLowerCase().contains(normalized));
        if (matches) {
          results.add(
            PronounSearchResult(
              id: 'advq-${advQ.id}',
              kind: SearchResultKind.question,
              title: advQ.prompt,
              subtitle: 'Advanced · Answer: ${advQ.options[advQ.correctIndex]}',
              badge: 'Question',
            ),
          );
        }
      }
    }

    return results;
  }

  static PronounTopic? _findTopic(List<PronounTopic> topics, String id) {
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }
}
