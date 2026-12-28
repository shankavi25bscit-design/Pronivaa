import 'package:flutter/material.dart';

import '../models/practice_attempt.dart';
import '../services/pronoun_search_service.dart';
import '../state/app_state.dart';
import 'activity_session_screen.dart';
import 'advanced_mode_screen.dart';
import 'beginner_mode_screen.dart';
import 'fill_in_blank_screen.dart';
import 'topic_detail_screen.dart';

/// Global search screen across pronoun categories, grammar lessons,
/// real-life examples, and practice questions.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  SearchResultKind? _selectedFilter;

  static const List<String> _popularQueries = [
    'mine',
    'who',
    'myself',
    'these',
    'subject',
    'each other',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openResult(PronounSearchResult result) {
    if (result.topic != null) {
      if (result.kind == SearchResultKind.question) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ActivitySessionScreen(
              appState: widget.appState,
              topic: result.topic!,
              mode: PracticeMode.quiz,
            ),
          ),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TopicDetailScreen(
              appState: widget.appState,
              topic: result.topic!,
            ),
          ),
        );
      }
      return;
    }

    if (result.id.startsWith('beg-')) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BeginnerModeScreen(appState: widget.appState),
        ),
      );
      return;
    }
    if (result.id.startsWith('adv-') || result.id.startsWith('advq-')) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AdvancedModeScreen(),
        ),
      );
      return;
    }
    if (result.id.startsWith('fib-')) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FillInBlankScreen(appState: widget.appState),
        ),
      );
    }
  }

  Color _badgeColor(SearchResultKind kind) {
    switch (kind) {
      case SearchResultKind.category:
        return const Color(0xFF2563EB);
      case SearchResultKind.lesson:
        return const Color(0xFF7C3AED);
      case SearchResultKind.example:
        return const Color(0xFF059669);
      case SearchResultKind.question:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final query = _controller.text;
    final results = PronounSearchService.search(
      query: query,
      topics: widget.appState.topics,
      filterKind: _selectedFilter,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Proniva'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search categories, lessons, examples, questions...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedFilter == null,
                  onSelected: (_) => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                for (final kind in SearchResultKind.values) ...[
                  ChoiceChip(
                    label: Text(kind.label),
                    selected: _selectedFilter == kind,
                    onSelected: (_) => setState(() {
                      _selectedFilter = _selectedFilter == kind ? null : kind;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Popular Searches',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _popularQueries.map((term) {
                          return ActionChip(
                            label: Text(term),
                            avatar: const Icon(Icons.search_rounded, size: 16),
                            onPressed: () {
                              _controller.text = term;
                              setState(() {});
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  )
                : results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No matches for "$query". Try another pronoun or topic.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = results[index];
                          final accent = _badgeColor(item.kind);
                          return Material(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openResult(item),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color:
                                        colorScheme.outlineVariant.withAlpha(130),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withAlpha(26),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.badge,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: accent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.title,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.subtitle,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
