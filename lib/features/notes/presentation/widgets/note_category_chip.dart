import 'package:firebase_notes_application/models/note_category.dart';
import 'package:flutter/material.dart';

/// Compact subtle badge indicating a note's category.
class NoteCategoryBadge extends StatelessWidget {
  const NoteCategoryBadge({super.key, required this.category});

  final NoteCategory category;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bg = category.backgroundFor(brightness);
    final fg = category.foregroundFor(brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Horizontal scrollable category filter strip for the Notes Dashboard.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final NoteCategory? selectedCategory;
  final ValueChanged<NoteCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            icon: Icons.grid_view_rounded,
            selected: selectedCategory == null,
            selectedBackground: theme.colorScheme.primary,
            selectedForeground: theme.colorScheme.onPrimary,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: 8),
          for (final category in NoteCategory.values) ...[
            _FilterPill(
              label: category.label,
              icon: category.icon,
              selected: selectedCategory == category,
              selectedBackground: category.backgroundFor(brightness),
              selectedForeground: category.foregroundFor(brightness),
              onTap: () =>
                  onSelected(selectedCategory == category ? null : category),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedBackground,
    required this.selectedForeground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedBackground;
  final Color selectedForeground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = selected
        ? selectedBackground
        : theme.colorScheme.surface.withValues(alpha: 0.85);
    final fg = selected
        ? selectedForeground
        : theme.colorScheme.onSurfaceVariant;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? selectedForeground.withValues(alpha: 0.28)
                  : theme.colorScheme.outline.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
