import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_popup_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/content/book_import_tutorial_dialog.dart';
import 'package:ieum_app/features/content/content_import_controller.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';

Future<void> showContentImportUploadSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.ieumTokens.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(IeumRadius.l)),
    ),
    builder: (ctx) => _ContentImportUploadSheet(ref: ref),
  );
}

Future<void> showContentImportReviewSheet(
  BuildContext context,
  WidgetRef ref,
  ImportJob job,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.ieumTokens.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(IeumRadius.l)),
    ),
    builder: (ctx) => _ContentImportReviewSheet(ref: ref, job: job),
  );
}

class _ContentImportUploadSheet extends StatefulWidget {
  const _ContentImportUploadSheet({required this.ref});

  final WidgetRef ref;

  @override
  State<_ContentImportUploadSheet> createState() =>
      _ContentImportUploadSheetState();
}

class _ContentImportUploadSheetState extends State<_ContentImportUploadSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _pathController = TextEditingController();
  final TextEditingController _pasteController = TextEditingController();

  String _kind = 'kosakata';
  String _level = 'topik1';
  String _rightsBasis = 'personal_use';
  String _pasteExt = '.md';
  String _localError = '';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowFirstTimeTutorial();
    });
  }

  Future<void> _maybeShowFirstTimeTutorial() async {
    if (!mounted) {
      return;
    }
    final store = widget.ref.read(progressStoreProvider);
    final seen = await store.hasSeenImportTutorial();
    if (!mounted || seen) {
      return;
    }
    await store.markImportTutorialSeen();
    if (!mounted) {
      return;
    }
    await _openTutorial();
  }

  Future<void> _openTutorial() async {
    await showBookImportTutorialDialog(
      context: context,
      ref: widget.ref,
      onUseTemplate: (template) {
        if (!mounted) {
          return;
        }
        setState(() {
          _pasteExt = '.md';
          _pasteController.text = template;
          _localError = '';
        });
      },
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pathController.dispose();
    _pasteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _localError = 'Judul wajib diisi');
      return;
    }

    Uint8List bytes;
    String filename;
    final path = _pathController.text.trim();
    final pasted = _pasteController.text.trim();

    if (path.isNotEmpty) {
      final file = File(path);
      if (!await file.exists()) {
        setState(() => _localError = 'File tidak ditemukan');
        return;
      }
      bytes = await file.readAsBytes();
      filename = path.split(Platform.pathSeparator).last;
    } else if (pasted.isNotEmpty) {
      bytes = Uint8List.fromList(utf8.encode(pasted));
      filename = 'notes$_pasteExt';
    } else {
      setState(() => _localError = 'Pilih path file atau tempel catatan');
      return;
    }

    setState(() {
      _submitting = true;
      _localError = '';
    });

    final job = await widget.ref
        .read(contentImportControllerProvider.notifier)
        .uploadImport(
          ImportUploadRequest(
            title: title,
            kind: _kind,
            level: _level,
            rightsBasis: _rightsBasis,
            filename: filename,
            bytes: bytes,
          ),
        );

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (job != null) {
      IeumFeedback.play(FeedbackType.complete);
      Navigator.of(context).pop();
    } else {
      final err = widget.ref.read(contentImportControllerProvider).errorMessage;
      setState(() => _localError = err ?? 'Gagal mengunggah file');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final profile = widget.ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.m,
        IeumSpace.m,
        IeumSpace.m + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.contentImportBookCta,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                PressableBlock(
                  key: const ValueKey('import_tutorial_reopen_btn'),
                  onTap: _openTutorial,
                  feedbackType: FeedbackType.open,
                  backgroundColor: tokens.surfaceMuted,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.s,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.sPlus,
                    vertical: IeumSpace.xsPlus,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.help_outline_rounded,
                        size: 16,
                        color: tokens.primaryAction,
                      ),
                      const SizedBox(width: IeumSpace.xxs),
                      Text(
                        l10n.importTutorialReopenCta,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.xs),
            Container(
              padding: const EdgeInsets.all(IeumSpace.s),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(color: tokens.border),
              ),
              child: Text(
                l10n.contentImportNotice,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: IeumSpace.s),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.contentImportTitleLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: IeumSpace.s),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _kind,
                    decoration: InputDecoration(
                      labelText: l10n.contentImportKindLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'kosakata', child: Text('Kosakata')),
                      DropdownMenuItem(
                        value: 'tata_bahasa',
                        child: Text('Tata Bahasa'),
                      ),
                      DropdownMenuItem(value: 'teks', child: Text('Bacaan')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _kind = v);
                    },
                  ),
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _level,
                    decoration: InputDecoration(
                      labelText: l10n.contentImportLevelLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'basic', child: Text('Basic')),
                      DropdownMenuItem(value: 'topik1', child: Text('TOPIK I')),
                      DropdownMenuItem(
                        value: 'intermediate',
                        child: Text('Menengah'),
                      ),
                      DropdownMenuItem(
                          value: 'topik2', child: Text('TOPIK II')),
                      DropdownMenuItem(value: 'mixed', child: Text('Campuran')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _level = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.s),
            DropdownButtonFormField<String>(
              initialValue: _rightsBasis,
              decoration: InputDecoration(
                labelText: l10n.contentImportRightsLabel,
                border: const OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'personal_use',
                  child: Text('Catatan Pribadi (Privat)'),
                ),
                DropdownMenuItem(
                  value: 'own_work',
                  child: Text('Karya Sendiri'),
                ),
                DropdownMenuItem(
                  value: 'open_license',
                  child: Text('Lisensi Terbuka (CC/MIT)'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _rightsBasis = v);
              },
            ),
            const SizedBox(height: IeumSpace.s),
            TextField(
              controller: _pathController,
              decoration: InputDecoration(
                labelText: l10n.contentImportFilePathLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: IeumSpace.s),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.contentImportPasteLabel,
                    style: textTheme.bodySmall,
                  ),
                ),
                DropdownButton<String>(
                  value: _pasteExt,
                  items: const [
                    DropdownMenuItem(value: '.md', child: Text('.md')),
                    DropdownMenuItem(value: '.csv', child: Text('.csv')),
                    DropdownMenuItem(value: '.tsv', child: Text('.tsv')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _pasteExt = v);
                  },
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.xs),
            TextField(
              controller: _pasteController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: '사과 - apel\n학교 - sekolah',
                border: OutlineInputBorder(),
              ),
            ),
            if (_localError.isNotEmpty) ...[
              const SizedBox(height: IeumSpace.s),
              Text(
                _localError,
                style: textTheme.bodySmall?.copyWith(color: tokens.dangerText),
              ),
            ],
            const SizedBox(height: IeumSpace.m),
            VoxelButton(
              label: _submitting ? '...' : l10n.contentImportSubmitCta,
              onTap: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentImportReviewSheet extends StatefulWidget {
  const _ContentImportReviewSheet({required this.ref, required this.job});

  final WidgetRef ref;
  final ImportJob job;

  @override
  State<_ContentImportReviewSheet> createState() =>
      _ContentImportReviewSheetState();
}

class _ContentImportReviewSheetState extends State<_ContentImportReviewSheet> {
  List<ContentItem> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final loaded = await widget.ref
          .read(contentImportControllerProvider.notifier)
          .loadReviewItems(widget.job.jobId);
      if (!mounted) return;
      setState(() {
        _items = loaded;
        _loading = false;
      });
    } on ContentException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _editAndApprove(ContentItem item) async {
    final primaryCtrl = TextEditingController(text: item.koreanText);
    final secondaryCtrl = TextEditingController(text: item.secondaryText);
    final l10n =
        IeumL10n.of(widget.ref.read(profileProvider).preferredLanguage);

    final confirmed = await showIeumPopupDialog<bool>(
      context: context,
      icon: Icons.edit_note_rounded,
      title: l10n.contentImportApproveCta,
      secondaryLabel: l10n.contentCancelCta,
      primaryLabel: l10n.contentImportApproveCta,
      onPrimary: () => Navigator.of(context).pop(true),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: primaryCtrl,
            decoration: const InputDecoration(
              labelText: 'Teks Utama / Korea',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          TextField(
            controller: secondaryCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Arti / Penjelasan',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      primaryCtrl.dispose();
      secondaryCtrl.dispose();
      return;
    }

    final updatedPayload = Map<String, dynamic>.from(item.payload);
    if (item.type == 'kartu_kosakata') {
      updatedPayload['korean'] = primaryCtrl.text.trim();
      updatedPayload['meaning'] = secondaryCtrl.text.trim();
    } else if (item.type == 'soal_tata_bahasa') {
      updatedPayload['pattern'] = primaryCtrl.text.trim();
      updatedPayload['explanation'] = secondaryCtrl.text.trim();
    } else if (item.type == 'teks_bacaan') {
      updatedPayload['title'] = primaryCtrl.text.trim();
      updatedPayload['body'] = secondaryCtrl.text.trim();
    } else {
      updatedPayload['prompt'] = primaryCtrl.text.trim();
    }

    primaryCtrl.dispose();
    secondaryCtrl.dispose();

    setState(() => _busy = true);
    try {
      await widget.ref
          .read(contentImportControllerProvider.notifier)
          .approveReviewItem(widget.job.jobId, item.itemKey, updatedPayload);
      await _load();
    } on ContentException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discard(ContentItem item) async {
    setState(() => _busy = true);
    try {
      await widget.ref
          .read(contentImportControllerProvider.notifier)
          .discardReviewItem(widget.job.jobId, item.itemKey);
      await _load();
    } on ContentException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _publish() async {
    setState(() => _busy = true);
    final book = await widget.ref
        .read(contentImportControllerProvider.notifier)
        .publishJob(widget.job.jobId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (book != null) {
      IeumFeedback.play(FeedbackType.complete);
      Navigator.of(context).pop();
    } else {
      setState(() {
        _error =
            widget.ref.read(contentImportControllerProvider).errorMessage ??
                'Gagal menerbitkan buku';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final l10n =
        IeumL10n.of(widget.ref.watch(profileProvider).preferredLanguage);

    return Padding(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.contentImportReviewTitle}: ${widget.job.title}',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.s),
          if (_error.isNotEmpty) ...[
            Text(
              _error,
              style: textTheme.bodySmall?.copyWith(color: tokens.dangerText),
            ),
            const SizedBox(height: IeumSpace.s),
          ],
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_items.isEmpty)
            Text(l10n.contentImportNoReviewItems, style: textTheme.bodyMedium)
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: IeumSpace.xs),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final reason =
                      (item.payload['review_reason'] as String? ?? '').trim();
                  return Container(
                    padding: const EdgeInsets.all(IeumSpace.s),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.koreanText.isNotEmpty
                              ? item.koreanText
                              : item.type,
                          style: textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (reason.isNotEmpty)
                          Text(
                            reason,
                            style: textTheme.labelSmall
                                ?.copyWith(color: tokens.dangerText),
                          ),
                        const SizedBox(height: IeumSpace.xs),
                        Row(
                          children: [
                            PressableBlock(
                              onTap: _busy ? null : () => _editAndApprove(item),
                              backgroundColor: tokens.secondaryAction,
                              borderColor: tokens.secondaryActionBorder,
                              borderRadius: IeumRadius.s,
                              padding: const EdgeInsets.symmetric(
                                horizontal: IeumSpace.s,
                                vertical: IeumSpace.xs,
                              ),
                              child: Text(
                                l10n.contentImportApproveCta,
                                style: textTheme.labelSmall?.copyWith(
                                  color: tokens.onSecondaryAction,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: IeumSpace.xs),
                            PressableBlock(
                              onTap: _busy ? null : () => _discard(item),
                              backgroundColor: tokens.surface,
                              borderColor: tokens.border,
                              borderRadius: IeumRadius.s,
                              padding: const EdgeInsets.symmetric(
                                horizontal: IeumSpace.s,
                                vertical: IeumSpace.xs,
                              ),
                              child: Text(
                                l10n.contentImportDiscardCta,
                                style: textTheme.labelSmall?.copyWith(
                                  color: tokens.dangerText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: _busy ? '...' : l10n.contentImportPublishCta,
            onTap: _busy ? null : _publish,
          ),
        ],
      ),
    );
  }
}
