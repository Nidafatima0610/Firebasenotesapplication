import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/features/notes/controllers/notes_controller.dart';
import 'package:firebase_notes_application/features/notes/presentation/widgets/delete_note_dialog.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/noteflow_button.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Full-featured NoteFlow editor supporting both note creation (with draft
/// preservation) and real-time editing/deletion of existing Firestore notes.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId, this.initialNote});

  final String? noteId;
  final Note? initialNote;

  bool get isEditing => noteId != null;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _imageUrlController;

  NoteCategory _selectedCategory = NoteCategory.personal;
  Note? _existingNote;
  bool _isLoadingNote = false;
  String? _loadError;
  bool _restoredDraft = false;
  bool _showImageSection = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _imageUrlController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(notesControllerProvider.notifier).clearFeedback();
      }
    });

    if (widget.isEditing) {
      _initializeExistingNote();
    } else {
      _restoreDraftIfAvailable();
    }
  }

  void _initializeExistingNote() {
    final initial = widget.initialNote ?? _findNoteInStream(widget.noteId!);
    if (initial != null) {
      _applyExistingNote(initial);
      return;
    }

    setState(() => _isLoadingNote = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchNoteById());
  }

  Note? _findNoteInStream(String id) {
    final notes = ref.read(notesStreamProvider).value;
    if (notes == null) {
      return null;
    }
    for (final note in notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  Future<void> _fetchNoteById() async {
    final uid = ref.read(authStateProvider).value?.uid;
    final noteId = widget.noteId;
    if (uid == null || noteId == null) {
      if (mounted) {
        setState(() {
          _isLoadingNote = false;
          _loadError = 'Unable to load note without an active session.';
        });
      }
      return;
    }

    try {
      final fetched = await ref
          .read(notesServiceProvider)
          .fetchNote(userId: uid, noteId: noteId);
      if (!mounted) return;
      if (fetched == null) {
        setState(() {
          _isLoadingNote = false;
          _loadError = 'This note could not be found or was deleted.';
        });
      } else {
        _applyExistingNote(fetched);
      }
    } catch (error) {
      if (!mounted) return;
      final message = error is AppException
          ? error.message
          : FirebaseErrorMapper.mapNoteException(error).message;
      setState(() {
        _isLoadingNote = false;
        _loadError = message;
      });
    }
  }

  void _applyExistingNote(Note note) {
    setState(() {
      _existingNote = note;
      _isLoadingNote = false;
      _loadError = null;
      _titleController.text = note.title;
      _contentController.text = note.content;
      _selectedCategory = note.category;
      _imageUrlController.text = note.imageUrl ?? '';
      _showImageSection = note.hasImage;
    });
  }

  void _restoreDraftIfAvailable() {
    final draft = ref.read(notesControllerProvider.notifier).loadDraft();
    if (draft == null || draft.isEmpty) {
      return;
    }
    _titleController.text = draft.title;
    _contentController.text = draft.content;
    _selectedCategory = draft.category;
    _imageUrlController.text = draft.imageUrl ?? '';
    _showImageSection =
        draft.imageUrl != null && draft.imageUrl!.trim().isNotEmpty;
    _restoredDraft = true;
  }

  void _persistDraftIfCreating() {
    if (widget.isEditing) {
      return;
    }
    ref
        .read(notesControllerProvider.notifier)
        .saveDraft(
          NoteDraft(
            title: _titleController.text,
            content: _contentController.text,
            category: _selectedCategory,
            imageUrl: _imageUrlController.text,
          ),
        );
  }

  Future<void> _discardDraft() async {
    await ref.read(notesControllerProvider.notifier).clearDraft();
    if (!mounted) return;
    setState(() {
      _titleController.clear();
      _contentController.clear();
      _imageUrlController.clear();
      _selectedCategory = NoteCategory.personal;
      _showImageSection = false;
      _restoredDraft = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final controller = ref.read(notesControllerProvider.notifier);
    final imageUrl = _imageUrlController.text.trim().isEmpty
        ? null
        : _imageUrlController.text.trim();

    Note? saved;
    if (widget.isEditing && _existingNote != null) {
      saved = await controller.updateNote(
        existingNote: _existingNote!,
        title: _titleController.text,
        content: _contentController.text,
        category: _selectedCategory,
        imageUrl: imageUrl,
      );
    } else if (!widget.isEditing) {
      saved = await controller.createNote(
        title: _titleController.text,
        content: _contentController.text,
        category: _selectedCategory,
        imageUrl: imageUrl,
      );
    }

    if (!mounted || saved == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEditing
              ? 'Note updated in NoteFlow.'
              : 'Note saved to NoteFlow.',
        ),
      ),
    );
    _navigateBack();
  }

  Future<void> _deleteCurrentNote() async {
    final note = _existingNote;
    if (note == null) return;

    final confirmed = await showDeleteNoteDialog(
      context,
      noteTitle: note.title,
    );
    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(notesControllerProvider.notifier)
        .deleteNote(note.id);
    if (!mounted) return;

    if (deleted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Note deleted.')));
      _navigateBack();
    }
  }

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionState = ref.watch(notesControllerProvider);
    final dateFormat = DateFormat('MMM d, y • h:mm a');
    final now = DateTime.now();
    final createdText = dateFormat.format(
      (_existingNote?.createdAt ?? now).toLocal(),
    );
    final updatedText = dateFormat.format(
      (_existingNote?.updatedAt ?? now).toLocal(),
    );
    final previewUrl = _imageUrlController.text.trim();
    final hasValidPreviewUrl =
        NoteValidators.validateOptionalImageUrl(previewUrl) == null &&
        previewUrl.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to notes',
          onPressed: actionState.isBusy ? null : _navigateBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          if (widget.isEditing && _existingNote != null)
            IconButton(
              tooltip: 'Delete note',
              onPressed: actionState.isBusy ? null : _deleteCurrentNote,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
            ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(88, 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              onPressed:
                  actionState.isBusy || _isLoadingNote || _loadError != null
                  ? null
                  : _saveNote,
              child: actionState.isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: theme.colorScheme.onPrimary,
                      ),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: _isLoadingNote
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? Padding(
                      padding: Responsive.pagePadding(context),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBanner(
                            tone: BannerTone.error,
                            title: 'Unable to open note',
                            message: _loadError!,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: _navigateBack,
                            child: const Text('Return to Dashboard'),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: Responsive.pagePadding(context),
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(
                            Responsive.isCompact(context) ? 20 : 28,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (actionState.errorMessage != null) ...[
                                  StatusBanner(
                                    tone: BannerTone.error,
                                    message: actionState.errorMessage!,
                                    onDismiss: () => ref
                                        .read(notesControllerProvider.notifier)
                                        .clearFeedback(),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (_restoredDraft && !widget.isEditing) ...[
                                  StatusBanner(
                                    tone: BannerTone.warning,
                                    title: 'Unsaved draft restored',
                                    message: 'Your previous unsaved note draft was restored automatically.',
                                    onDismiss: _discardDraft,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (_existingNote?.isStarter == true)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .secondaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 13,
                                              color: theme
                                                  .colorScheme
                                                  .onSecondaryContainer,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              'Starter Note',
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSecondaryContainer,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    _MetadataItem(
                                      icon: Icons.calendar_today_outlined,
                                      label: 'Created: $createdText',
                                    ),
                                    if (widget.isEditing)
                                      _MetadataItem(
                                        icon: Icons.update_rounded,
                                        label: 'Updated: $updatedText',
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Category',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: NoteCategory.values.map((category) {
                                    final selected =
                                        _selectedCategory == category;
                                    final brightness = theme.brightness;
                                    return ChoiceChip(
                                      selected: selected,
                                      showCheckmark: false,
                                      avatar: Icon(
                                        category.icon,
                                        size: 16,
                                        color: selected
                                            ? category.foregroundFor(brightness)
                                            : theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                      ),
                                      label: Text(category.label),
                                      selectedColor: category.backgroundFor(
                                        brightness,
                                      ),
                                      labelStyle: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: selected
                                                ? category.foregroundFor(
                                                    brightness,
                                                  )
                                                : theme.colorScheme.onSurface,
                                          ),
                                      side: BorderSide(
                                        color: selected
                                            ? category
                                                  .foregroundFor(brightness)
                                                  .withValues(alpha: 0.4)
                                            : theme.colorScheme.outline,
                                      ),
                                      onSelected: actionState.isBusy
                                          ? null
                                          : (_) {
                                              setState(
                                                () => _selectedCategory =
                                                    category,
                                              );
                                              _persistDraftIfCreating();
                                            },
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Title',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _titleController,
                                  enabled: !actionState.isBusy,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  textInputAction: TextInputAction.next,
                                  scrollPadding: const EdgeInsets.only(
                                    bottom: 120,
                                  ),
                                  style: theme.textTheme.titleLarge,
                                  decoration: const InputDecoration(
                                    hintText: 'Give your note a clear title...',
                                  ),
                                  validator: NoteValidators.validateTitle,
                                  onChanged: (_) {
                                    ref
                                        .read(notesControllerProvider.notifier)
                                        .clearFeedback();
                                    _persistDraftIfCreating();
                                  },
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Content',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _contentController,
                                  enabled: !actionState.isBusy,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  minLines: 8,
                                  maxLines: null,
                                  keyboardType: TextInputType.multiline,
                                  scrollPadding: const EdgeInsets.only(
                                    bottom: 140,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Write your thoughts, tasks, or study notes here...',
                                    alignLabelWithHint: true,
                                  ),
                                  validator: NoteValidators.validateContent,
                                  onChanged: (_) {
                                    ref
                                        .read(notesControllerProvider.notifier)
                                        .clearFeedback();
                                    _persistDraftIfCreating();
                                  },
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    TextButton.icon(
                                      onPressed: actionState.isBusy
                                          ? null
                                          : () => setState(
                                              () => _showImageSection =
                                                  !_showImageSection,
                                            ),
                                      icon: Icon(
                                        _showImageSection
                                            ? Icons.expand_less_rounded
                                            : Icons
                                                  .add_photo_alternate_outlined,
                                        size: 19,
                                      ),
                                      label: Text(
                                        _showImageSection
                                            ? 'Hide image attachment'
                                            : 'Attach image URL (optional)',
                                      ),
                                    ),
                                    if (previewUrl.isNotEmpty)
                                      TextButton.icon(
                                        onPressed: actionState.isBusy
                                            ? null
                                            : () {
                                                setState(() {
                                                  _imageUrlController.clear();
                                                  _showImageSection = false;
                                                });
                                                _persistDraftIfCreating();
                                              },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Remove image'),
                                      ),
                                  ],
                                ),
                                if (_showImageSection) ...[
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _imageUrlController,
                                    enabled: !actionState.isBusy,
                                    keyboardType: TextInputType.url,
                                    scrollPadding: const EdgeInsets.only(
                                      bottom: 120,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText:
                                          'https://example.com/note-image.png',
                                      prefixIcon: Icon(
                                        Icons.link_rounded,
                                        size: 20,
                                      ),
                                    ),
                                    validator:
                                        NoteValidators.validateOptionalImageUrl,
                                    onChanged: (_) {
                                      setState(() {});
                                      _persistDraftIfCreating();
                                    },
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'NoteFlow stays 100% free on Firebase Spark; binary Firebase Storage uploads (which require Blaze billing) are skipped in favor of optional image URLs.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (hasValidPreviewUrl) ...[
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxHeight: 220,
                                        ),
                                        child: Image.network(
                                          previewUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            height: 110,
                                            color: theme
                                                .colorScheme
                                                .surfaceContainer,
                                            alignment: Alignment.center,
                                            child: Text(
                                              'Unable to load preview for this URL',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                                const SizedBox(height: 24),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: AppConstants.maxAuthCardWidth,
                                  ),
                                  child: NoteFlowButton(
                                    label: widget.isEditing
                                        ? 'Save Changes'
                                        : 'Create Note',
                                    icon: Icons.check_rounded,
                                    isLoading: actionState.isSaving,
                                    onPressed: _saveNote,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataItem extends StatelessWidget {
  const _MetadataItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
