import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../widgets/responsive_layout.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'practice_screen.dart';
import 'progress_screen.dart';
import 'search_screen.dart';

/// Main scaffold hosting the 4-tab NavigationBar and quick appearance settings.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.appState,
  });

  final AppState appState;

  static const List<String> _titles = [
    'Proniva',
    'Learn Pronouns',
    'Practice',
    'Your Progress',
  ];

  void _openSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final theme = Theme.of(context);
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Display & Accessibility',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Personalize how Proniva looks. Changes save offline automatically.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Theme',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_rounded),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_rounded),
                          ),
                        ],
                        selected: {appState.settings.themeMode},
                        onSelectionChanged: (selection) {
                          appState.setThemeMode(selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Large Text Mode'),
                      subtitle: const Text(
                        'Increases reading size across explanations and quizzes',
                      ),
                      value: appState.settings.largeTextEnabled,
                      onChanged: (value) {
                        appState.setLargeTextEnabled(value);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('High Contrast Colors'),
                      subtitle: const Text(
                        'Boosts text and border contrast for clearer reading',
                      ),
                      value: appState.settings.highContrastEnabled,
                      onChanged: (value) {
                        appState.setHighContrastEnabled(value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.storage_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Local Database Active · ${appState.attempts.length} sessions · ${appState.bookmarkedTopicIds.length} bookmarks · ${appState.unlockedAchievementsCount} badges',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            appState.currentUser != null
                                ? Icons.person_rounded
                                : Icons.person_outline_rounded,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.currentUser?.fullName ??
                                    'Guest Session',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                appState.currentUser?.email ??
                                    'Sign in to link your local profile',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            appState.logout();
                          },
                          icon: Icon(
                            appState.currentUser != null
                                ? Icons.logout_rounded
                                : Icons.login_rounded,
                            size: 18,
                          ),
                          label: Text(
                            appState.currentUser != null
                                ? 'Sign Out'
                                : 'Sign In',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final tabIndex = appState.selectedTabIndex;

        final screens = [
          HomeScreen(appState: appState),
          LearnScreen(appState: appState),
          PracticeScreen(appState: appState),
          ProgressScreen(appState: appState),
        ];

        final width = MediaQuery.sizeOf(context).width;
        final useRail = ResponsiveBreakpoints.useNavigationRail(width);
        final extendedRail = ResponsiveBreakpoints.isDesktop(width);
        final colorScheme = Theme.of(context).colorScheme;

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
                appState.setTab(0),
            const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
                appState.setTab(1),
            const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
                appState.setTab(2),
            const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
                appState.setTab(3),
            const SingleActivator(LogicalKeyboardKey.keyS, alt: true): () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SearchScreen(appState: appState),
                ),
              );
            },
          },
          child: Focus(
            autofocus: true,
            child: FocusTraversalGroup(
              child: Scaffold(
              appBar: AppBar(
                title: Semantics(
                  header: true,
                  child: Row(
                    children: [
                      if (tabIndex == 0) ...[
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.auto_stories_rounded,
                            size: 18,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        _titles[tabIndex],
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
            actions: [
              IconButton(
                tooltip: 'Search lessons, examples & questions',
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SearchScreen(appState: appState),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Display & accessibility settings',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => _openSettingsSheet(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Row(
            children: [
              if (useRail) ...[
                NavigationRail(
                  selectedIndex: tabIndex,
                  onDestinationSelected: appState.setTab,
                  extended: extendedRail,
                  labelType: extendedRail
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: Text('Learn'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.edit_note_outlined),
                      selectedIcon: Icon(Icons.edit_note_rounded),
                      label: Text('Practice'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights_rounded),
                      label: Text('Progress'),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: colorScheme.outlineVariant.withAlpha(110),
                ),
              ],
              Expanded(
                child: ResponsivePageBody(
                  child: IndexedStack(
                    index: tabIndex,
                    children: screens,
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: colorScheme.outlineVariant.withAlpha(110),
                      ),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: tabIndex,
                    onDestinationSelected: appState.setTab,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book_rounded),
                        label: 'Learn',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.edit_note_outlined),
                        selectedIcon: Icon(Icons.edit_note_rounded),
                        label: 'Practice',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.insights_outlined),
                        selectedIcon: Icon(Icons.insights_rounded),
                        label: 'Progress',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
