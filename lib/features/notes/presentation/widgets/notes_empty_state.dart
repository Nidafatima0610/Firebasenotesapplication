import 'package:firebase_notes_application/models/note_category.dart';
import 'package:flutter/material.dart';

/// Empty-state card shown either when a user has no notes yet or when active
/// search/category filters return zero matches.
class NotesEmptyState extends StatelessWidget {
  const NotesEmptyState.firstTime({
    Key? key,
    required VoidCallback onCreateNote,
  }) : this._(false, '', null, onCreateNote, key: key);

  const NotesEmptyState.noResults({
    Key? key,
    required String query,
    required NoteCategory? category,
    required VoidCallback onClearFilters,
  }) : this._(true, query, category, onClearFilters, key: key);

  const NotesEmptyState._(
    this._isFilterEmpty,
    this._query,
    this._category,
    this._onAction, {
    super.key,
  });

  final bool _isFilterEmpty;
  final String _query;
  final NoteCategory? _category;
  final VoidCallback _onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final title = _isFilterEmpty
        ? 'No matching notes found'
        : 'Your NoteFlow space is ready';

    final subtitle = _isFilterEmpty
        ? _buildFilterSubtitle()
        : 'All caught up! Capture a quick thought, daily goal, or study summary anytime.';

    final buttonLabel = _isFilterEmpty ? 'Clear Filters' : 'Create First Note';
    final icon = _isFilterEmpty
        ? Icons.search_off_rounded
        : Icons.note_add_outlined;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                if (!_isFilterEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _QuickTag(label: 'Personal'),
                      _QuickTag(label: 'Work'),
                      _QuickTag(label: 'Study'),
                      _QuickTag(label: 'Ideas'),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: 210,
                  child: FilledButton.icon(
                    onPressed: _onAction,
                    icon: Icon(
                      _isFilterEmpty
                          ? Icons.filter_alt_off_rounded
                          : Icons.add_rounded,
                    ),
                    label: Text(buttonLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _buildFilterSubtitle() {
    final hasQuery = _query.trim().isNotEmpty;
    if (hasQuery && _category != null) {
      return 'No notes in ${_category.label} matched "${_query.trim()}". Try another keyword or reset your filters.';
    }
    if (hasQuery) {
      return 'No notes matched "${_query.trim()}". Check your spelling or clear the search bar.';
    }
    if (_category != null) {
      return 'You do not have any notes in ${_category.label} yet.';
    }
    return 'Try adjusting your filters.';
  }
}

class _QuickTag extends StatelessWidget {
  const _QuickTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.7),
        ),
      ),
      child: Text(label, style: theme.textTheme.labelMedium),
    );
  }
}
