import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/content/book_import_template.dart';
import 'package:ieum_app/state/session_controller.dart';

Future<void> showBookImportTutorialDialog({
  required BuildContext context,
  required WidgetRef ref,
  ValueChanged<String>? onUseTemplate,
}) async {
  IeumFeedback.play(FeedbackType.open);
  await showIeumDialog<void>(
    context: context,
    builder: (dialogContext) => _BookImportTutorialDialog(
      ref: ref,
      onUseTemplate: onUseTemplate,
    ),
  );
}

class _BookImportTutorialDialog extends StatefulWidget {
  const _BookImportTutorialDialog({
    required this.ref,
    this.onUseTemplate,
  });

  final WidgetRef ref;
  final ValueChanged<String>? onUseTemplate;

  @override
  State<_BookImportTutorialDialog> createState() =>
      _BookImportTutorialDialogState();
}

class _BookImportTutorialDialogState extends State<_BookImportTutorialDialog> {
  String _statusText = '';
  bool _isError = false;
  bool _busy = false;

  Future<void> _downloadTemplate(IeumL10n l10n) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _statusText = '';
      _isError = false;
    });
    try {
      final content = await loadBookImportTemplate();
      final saver = widget.ref.read(bookImportTemplateSaverProvider);
      final savedPath = await saver(bookImportTemplateFilename, content);
      if (!mounted) {
        return;
      }
      IeumFeedback.play(FeedbackType.complete);
      setState(() {
        _busy = false;
        _isError = false;
        _statusText = l10n.importTutorialTemplateSaved(savedPath);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      IeumFeedback.play(FeedbackType.error);
      setState(() {
        _busy = false;
        _isError = true;
        _statusText = l10n.importTutorialSaveFailed;
      });
    }
  }

  Future<void> _copyPrompt(IeumL10n l10n) async {
    await Clipboard.setData(
      const ClipboardData(text: defaultBookImportConversionPrompt),
    );
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.toggle);
    setState(() {
      _isError = false;
      _statusText = l10n.importTutorialPromptCopied;
    });
  }

  Future<void> _useTemplate() async {
    final callback = widget.onUseTemplate;
    if (callback == null || _busy) {
      return;
    }
    setState(() => _busy = true);
    final content = await loadBookImportTemplate();
    if (!mounted) {
      return;
    }
    callback(content);
    IeumFeedback.play(FeedbackType.complete);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final lang = widget.ref.read(profileProvider).preferredLanguage;
    final l10n = IeumL10n.of(lang);

    return AlertDialog(
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(IeumRadius.l),
        side: BorderSide(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      title: Row(
        children: [
          Icon(Icons.menu_book_rounded, color: tokens.primaryAction),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              l10n.importTutorialTitle,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepTile(
                tokens: tokens,
                textTheme: textTheme,
                title: l10n.importTutorialStep1Title,
                body: l10n.importTutorialStep1Body,
              ),
              const SizedBox(height: IeumSpace.s),
              _StepTile(
                tokens: tokens,
                textTheme: textTheme,
                title: l10n.importTutorialStep2Title,
                body: l10n.importTutorialStep2Body,
              ),
              const SizedBox(height: IeumSpace.s),
              _StepTile(
                tokens: tokens,
                textTheme: textTheme,
                title: l10n.importTutorialStep3Title,
                body: l10n.importTutorialStep3Body,
              ),
              const SizedBox(height: IeumSpace.m),
              PressableBlock(
                key: const ValueKey('import_tutorial_download_template_btn'),
                onTap: _busy ? null : () => _downloadTemplate(l10n),
                feedbackType: FeedbackType.open,
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.sPlus,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.download_rounded,
                      size: 18,
                      color: tokens.primaryAction,
                    ),
                    const SizedBox(width: IeumSpace.xs),
                    Flexible(
                      child: Text(
                        l10n.importTutorialDownloadTemplateCta,
                        textAlign: TextAlign.center,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: IeumSpace.xs),
              PressableBlock(
                key: const ValueKey('import_tutorial_copy_prompt_btn'),
                onTap: () => _copyPrompt(l10n),
                feedbackType: FeedbackType.toggle,
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.sPlus,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: tokens.textSecondary,
                    ),
                    const SizedBox(width: IeumSpace.xs),
                    Flexible(
                      child: Text(
                        l10n.importTutorialCopyPromptCta,
                        textAlign: TextAlign.center,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onUseTemplate != null) ...[
                const SizedBox(height: IeumSpace.xs),
                PressableBlock(
                  key: const ValueKey('import_tutorial_use_template_btn'),
                  onTap: _busy ? null : _useTemplate,
                  feedbackType: FeedbackType.open,
                  backgroundColor: tokens.secondaryAction,
                  borderColor: tokens.secondaryActionBorder,
                  borderRadius: IeumRadius.s,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.sPlus,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        size: 18,
                        color: tokens.onSecondaryAction,
                      ),
                      const SizedBox(width: IeumSpace.xs),
                      Flexible(
                        child: Text(
                          l10n.importTutorialUseTemplateCta,
                          textAlign: TextAlign.center,
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.onSecondaryAction,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_statusText.isNotEmpty) ...[
                const SizedBox(height: IeumSpace.s),
                Container(
                  padding: const EdgeInsets.all(IeumSpace.s),
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.s),
                    border: Border.all(
                      color:
                          _isError ? tokens.dangerBorder : tokens.successBorder,
                    ),
                  ),
                  child: Text(
                    _statusText,
                    style: textTheme.bodySmall?.copyWith(
                      color: _isError ? tokens.dangerText : tokens.successText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        VoxelButton(
          key: const ValueKey('import_tutorial_close_btn'),
          label: l10n.importTutorialDoneCta,
          variant: VoxelButtonVariant.primary,
          expand: true,
          onTap: () {
            IeumFeedback.play(FeedbackType.close);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.tokens,
    required this.textTheme,
    required this.title,
    required this.body,
  });

  final IeumThemeTokens tokens;
  final TextTheme textTheme;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.sPlus),
      decoration: BoxDecoration(
        color: tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: IeumSpace.xxs),
          Text(
            body,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
