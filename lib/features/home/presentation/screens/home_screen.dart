import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/features/auth/controllers/auth_controller.dart';
import 'package:firebase_notes_application/features/auth/presentation/widgets/firebase_setup_notice.dart';
import 'package:firebase_notes_application/features/notes/controllers/notes_controller.dart';
import 'package:firebase_notes_application/features/notes/presentation/widgets/delete_note_dialog.dart';
import 'package:firebase_notes_application/features/notes/presentation/widgets/note_card.dart';
import 'package:firebase_notes_application/features/notes/presentation/widgets/note_category_chip.dart';
import 'package:firebase_notes_application/features/notes/presentation/widgets/notes_empty_state.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/providers/theme_provider.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/logout_confirmation_dialog.dart';
import 'package:firebase_notes_application/widgets/noteflow_logo.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:firebase_notes_application/widgets/sync_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Phase 2 NoteFlow Home Dashboard with real-time Cloud Firestore notes,
/// search, category filtering, grid/list layout, profile menu, and FAB.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(notesSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _timeOfDayGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    ref.read(notesSearchQueryProvider.notifier).clear();
    ref.read(selectedNoteCategoryProvider.notifier).clear();
  }

  Future<void> _handleDeleteNote(Note note) async {
    final confirmed = await showDeleteNoteDialog(
      context,
      noteTitle: note.title,
    );
    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(notesControllerProvider.notifier)
        .deleteNote(note.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Note deleted.'
              : (ref.read(notesControllerProvider).errorMessage ??
                    'Unable to delete note.'),
        ),
      ),
    );
  }

  Future<void> _handleSignOut() async {
    final confirmed = await showLogoutConfirmationDialog(context);
    if (!confirmed || !mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final userAsync = ref.watch(currentUserProfileProvider);
    final liveAuthUser = ref.watch(authStateProvider).value;
    final authUser = liveAuthUser ?? userAsync.value;
    final authActionState = ref.watch(authControllerProvider);

    final allNotesAsync = ref.watch(notesStreamProvider);
    final filteredNotesAsync = ref.watch(filteredNotesProvider);
    final recentNotes = ref.watch(recentNotesProvider);
    final searchQuery = ref.watch(notesSearchQueryProvider);
    final selectedCategory = ref.watch(selectedNoteCategoryProvider);
    final isGrid = ref.watch(notesGridLayoutProvider);

    final displayName = authUser?.displayName ?? 'NoteFlow Member';
    final email = authUser?.email ?? '';
    final initials = authUser?.initials ?? 'N';
    final todayLabel = DateFormat('EEEE, MMMM d, y').format(DateTime.now());
    final allNotes = allNotesAsync.value ?? const <Note>[];
    final hasActiveFilters =
        searchQuery.trim().isNotEmpty || selectedCategory != null;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newNote),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note'),
      ),
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: Responsive.pagePadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DashboardTopBar(
                      initials: initials,
                      displayName: displayName,
                      email: email,
                      isDark: isDark,
                      isSigningOut: authActionState.isLoading,
                      onToggleTheme: () => ref
                          .read(themeModeProvider.notifier)
                          .toggleLightDark(theme.brightness),
                      onOpenProfile: () => context.push(AppRoutes.profile),
                      onOpenSettings: () => context.push(AppRoutes.settings),
                      onOpenHelp: () => context.push(AppRoutes.help),
                      onOpenAbout: () => context.push(AppRoutes.about),
                      onSignOut: _handleSignOut,
                    ),
                    const SizedBox(height: 14),
                    const FirebaseSetupNotice(),
                    if (authActionState.errorMessage != null) ...[
                      StatusBanner(
                        tone: BannerTone.error,
                        message: authActionState.errorMessage!,
                        onDismiss: () => ref
                            .read(authControllerProvider.notifier)
                            .clearFeedback(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _GreetingHeader(
                      greeting: '${_timeOfDayGreeting()}, $displayName',
                      dateLabel: todayLabel,
                      totalNotes: allNotes.length,
                      onAddNote: () => context.push(AppRoutes.newNote),
                    ),
                    const SizedBox(height: 14),
                    _SearchAndLayoutRow(
                      searchController: _searchController,
                      searchQuery: searchQuery,
                      isGrid: isGrid,
                      onQueryChanged: (value) => ref
                          .read(notesSearchQueryProvider.notifier)
                          .setQuery(value),
                      onClearSearch: () {
                        _searchController.clear();
                        ref.read(notesSearchQueryProvider.notifier).clear();
                      },
                      onToggleLayout: () =>
                          ref.read(notesGridLayoutProvider.notifier).toggle(),
                    ),
                    const SizedBox(height: 12),
                    CategoryFilterBar(
                      selectedCategory: selectedCategory,
                      onSelected: (category) => ref
                          .read(selectedNoteCategoryProvider.notifier)
                          .select(category),
                    ),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: filteredNotesAsync.when(
                        loading: () =>
                            const _NotesLoadingState(key: ValueKey('loading')),
                        error: (error, _) {
                          final message = error is AppException
                              ? error.message
                              : FirebaseErrorMapper.mapNoteException(error)
                                    .message;
                          return _NotesErrorState(
                            key: const ValueKey('error'),
                            message: message,
                            onRetry: () => ref.invalidate(notesStreamProvider),
                          );
                        },
                        data: (filteredNotes) {
                          if (allNotes.isEmpty) {
                            return NotesEmptyState.firstTime(
                              key: const ValueKey('empty'),
                              onCreateNote: () =>
                                  context.push(AppRoutes.newNote),
                            );
                          }

                          if (filteredNotes.isEmpty) {
                            return NotesEmptyState.noResults(
                              key: const ValueKey('no-results'),
                              query: searchQuery,
                              category: selectedCategory,
                              onClearFilters: _clearSearchAndFilters,
                            );
                          }

                          return Column(
                            key: const ValueKey('notes-list'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!hasActiveFilters &&
                                  allNotes.length > 3 &&
                                  recentNotes.isNotEmpty) ...[
                                _SectionHeader(
                                  title: 'Recent Notes',
                                  trailing: '${recentNotes.length} latest',
                                ),
                                const SizedBox(height: 10),
                                _RecentNotesStrip(
                                  notes: recentNotes,
                                  onTapNote: (note) => context.push(
                                    AppRoutes.editNotePath(note.id),
                                    extra: note,
                                  ),
                                  onDeleteNote: _handleDeleteNote,
                                ),
                                const SizedBox(height: 20),
                              ],
                              _SectionHeader(
                                title: hasActiveFilters
                                    ? 'Matching Notes'
                                    : 'All Notes',
                                trailing:
                                    '${filteredNotes.length} ${filteredNotes.length == 1 ? 'note' : 'notes'}',
                              ),
                              const SizedBox(height: 12),
                              _NotesCollectionLayout(
                                notes: filteredNotes,
                                isGrid: isGrid,
                                onTapNote: (note) => context.push(
                                  AppRoutes.editNotePath(note.id),
                                  extra: note,
                                ),
                                onDeleteNote: _handleDeleteNote,
                              ),
                              const SizedBox(height: 76),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardTopBar extends StatelessWidget {
  const _DashboardTopBar({
    required this.initials,
    required this.displayName,
    required this.email,
    required this.isDark,
    required this.isSigningOut,
    required this.onToggleTheme,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onOpenHelp,
    required this.onOpenAbout,
    required this.onSignOut,
  });

  final String initials;
  final String displayName;
  final String email;
  final bool isDark;
  final bool isSigningOut;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenHelp;
  final VoidCallback onOpenAbout;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        const Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NoteFlowLogo(size: 38, showWordmark: true),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
          onPressed: onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
        ),
        const SizedBox(width: 10),
        PopupMenuButton<String>(
          tooltip: 'Profile menu',
          offset: const Offset(0, 48),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                onOpenProfile();
              case 'settings':
                onOpenSettings();
              case 'help':
                onOpenHelp();
              case 'about':
                onOpenAbout();
              case 'logout':
                if (!isSigningOut) onSignOut();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(displayName, style: theme.textTheme.titleSmall),
                  if (email.isNotEmpty)
                    Text(email, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('Profile'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'settings',
              child: Row(
                children: [
                  Icon(Icons.settings_outlined, size: 18),
                  SizedBox(width: 10),
                  Text('Settings'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'help',
              child: Row(
                children: [
                  Icon(Icons.help_outline_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('Help & Support'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'about',
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 18),
                  SizedBox(width: 10),
                  Text('About NoteFlow'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(
                    Icons.logout_rounded,
                    size: 18,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Sign Out',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.greeting,
    required this.dateLabel,
    required this.totalNotes,
    required this.onAddNote,
  });

  final String greeting;
  final String dateLabel;
  final int totalNotes;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final countText = totalNotes == 1 ? '1 Note' : '$totalNotes Notes';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.darkSurfaceElevated, const Color(0xFF231F49)]
              : [AppColors.lightSurface, AppColors.lavenderMuted],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.75),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 14,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.today_rounded,
                    size: 14,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(dateLabel, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SyncStatusChip(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 14,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      countText,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  textStyle: theme.textTheme.labelMedium,
                ),
                onPressed: onAddNote,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add Note'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchAndLayoutRow extends StatelessWidget {
  const _SearchAndLayoutRow({
    required this.searchController,
    required this.searchQuery,
    required this.isGrid,
    required this.onQueryChanged,
    required this.onClearSearch,
    required this.onToggleLayout,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final bool isGrid;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onToggleLayout;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search notes by title or content...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close_rounded, size: 19),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filledTonal(
          tooltip: isGrid ? 'Switch to list view' : 'Switch to grid view',
          onPressed: onToggleLayout,
          icon: Icon(
            isGrid ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 12),
        Text(trailing, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _RecentNotesStrip extends StatelessWidget {
  const _RecentNotesStrip({
    required this.notes,
    required this.onTapNote,
    required this.onDeleteNote,
  });

  final List<Note> notes;
  final ValueChanged<Note> onTapNote;
  final ValueChanged<Note> onDeleteNote;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < notes.length; i++) ...[
                Expanded(
                  child: NoteCard(
                    note: notes[i],
                    isCompact: true,
                    onTap: () => onTapNote(notes[i]),
                    onDelete: () => onDeleteNote(notes[i]),
                  ),
                ),
                if (i < notes.length - 1) const SizedBox(width: 14),
              ],
            ],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < notes.length; i++) ...[
                SizedBox(
                  width: 268,
                  child: NoteCard(
                    note: notes[i],
                    isCompact: true,
                    onTap: () => onTapNote(notes[i]),
                    onDelete: () => onDeleteNote(notes[i]),
                  ),
                ),
                if (i < notes.length - 1) const SizedBox(width: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NotesCollectionLayout extends StatelessWidget {
  const _NotesCollectionLayout({
    required this.notes,
    required this.isGrid,
    required this.onTapNote,
    required this.onDeleteNote,
  });

  final List<Note> notes;
  final bool isGrid;
  final ValueChanged<Note> onTapNote;
  final ValueChanged<Note> onDeleteNote;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = !isGrid
            ? 1
            : constraints.maxWidth >= 1000
            ? 3
            : constraints.maxWidth >= 560
            ? 2
            : 1;

        if (columns == 1) {
          return Column(
            children: [
              for (var i = 0; i < notes.length; i++) ...[
                NoteCard(
                  note: notes[i],
                  onTap: () => onTapNote(notes[i]),
                  onDelete: () => onDeleteNote(notes[i]),
                ),
                if (i < notes.length - 1) const SizedBox(height: 14),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < notes.length; i += columns) {
          final rowNotes = notes.sublist(
            i,
            (i + columns) > notes.length ? notes.length : (i + columns),
          );
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  Expanded(
                    child: j < rowNotes.length
                        ? NoteCard(
                            note: rowNotes[j],
                            onTap: () => onTapNote(rowNotes[j]),
                            onDelete: () => onDeleteNote(rowNotes[j]),
                          )
                        : const SizedBox.shrink(),
                  ),
                  if (j < columns - 1) const SizedBox(width: 14),
                ],
              ],
            ),
          );
          if (i + columns < notes.length) {
            rows.add(const SizedBox(height: 14));
          }
        }

        return Column(children: rows);
      },
    );
  }
}

class _NotesLoadingState extends StatelessWidget {
  const _NotesLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text('Syncing your notes...', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Connecting to Cloud Firestore for your latest updates.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesErrorState extends StatelessWidget {
  const _NotesErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusBanner(
              tone: BannerTone.error,
              title: 'Could not sync notes',
              message: message,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 170,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Retry Sync',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
