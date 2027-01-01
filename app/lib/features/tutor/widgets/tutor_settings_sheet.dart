import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/state/tutor_controller.dart';

Future<void> showTutorSettingsSheet({
  required BuildContext context,
  required IeumL10n l10n,
  required TutorSandboxSettings initial,
  required Future<void> Function(TutorSandboxSettings next) onApply,
  required VoidCallback onConfirmClearChat,
}) {
  var focus = initial.focusSkill;
  var style = initial.teachingStyle;
  var mock = initial.useSandboxMock;
  final customCtrl = TextEditingController(text: initial.customPrompt);

  const skills = [
    'general',
    'reading',
    'listening',
    'writing',
    'speaking',
    'grammar',
  ];
  const styles = ['gentle', 'structured', 'exam_coach'];

  return showIeumSheet<void>(
    context: context,
    builder: (sheetContext) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final tokens = sheetContext.ieumTokens;
        final textTheme = Theme.of(sheetContext).textTheme;
        return Padding(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: ListView(
            children: [
              Text(l10n.tutorSettingsLabel, style: textTheme.titleMedium),
              const SizedBox(height: IeumSpace.s),
              Text(
                l10n.tutorScopeBody,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              Text(l10n.tutorSandboxFocusLabel, style: textTheme.bodySmall),
              const SizedBox(height: IeumSpace.xs),
              Wrap(
                spacing: IeumSpace.xs,
                runSpacing: IeumSpace.xs,
                children: skills.map((s) {
                  final active = focus == s;
                  return PressableBlock(
                    onTap: () => setSheetState(() => focus = s),
                    backgroundColor:
                        active ? tokens.secondaryAction : tokens.surfaceMuted,
                    borderColor:
                        active ? tokens.secondaryActionBorder : tokens.border,
                    borderRadius: IeumRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.xs,
                    ),
                    child: Text(
                      l10n.tutorSkillLabel(s),
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: active
                            ? tokens.onSecondaryAction
                            : tokens.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: IeumSpace.s),
              Text(l10n.tutorSandboxStyleLabel, style: textTheme.bodySmall),
              const SizedBox(height: IeumSpace.xs),
              Wrap(
                spacing: IeumSpace.xs,
                runSpacing: IeumSpace.xs,
                children: styles.map((st) {
                  final active = style == st;
                  return PressableBlock(
                    onTap: () => setSheetState(() => style = st),
                    backgroundColor:
                        active ? tokens.badgeAccent : tokens.surfaceMuted,
                    borderColor:
                        active ? tokens.badgeAccentBorder : tokens.border,
                    borderRadius: IeumRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.xs,
                    ),
                    child: Text(
                      l10n.tutorStyleLabel(st),
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color:
                            active ? tokens.onBadgeAccent : tokens.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: IeumSpace.s),
                Material(
                  color: IeumColors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Backend Sandbox Preview',
                      style: textTheme.bodySmall,
                    ),
                    value: mock,
                    onChanged: (v) => setSheetState(() => mock = v),
                  ),
                ),
              ],
              const SizedBox(height: IeumSpace.s),
              TextField(
                controller: customCtrl,
                decoration: InputDecoration(
                  hintText: l10n.tutorSandboxCustomHint,
                  filled: true,
                  fillColor: tokens.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(IeumRadius.s),
                  ),
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              VoxelButton(
                label: l10n.tutorSandboxApplyCta,
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: () async {
                  final next = initial.copyWith(
                    focusSkill: focus,
                    teachingStyle: style,
                    customPrompt: customCtrl.text.trim(),
                    useSandboxMock: mock,
                  );
                  await onApply(next);
                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                  }
                },
              ),
              const SizedBox(height: IeumSpace.s),
              VoxelButton(
                label: l10n.tutorResetChat,
                variant: VoxelButtonVariant.surface,
                expand: true,
                onTap: () async {
                  final confirmed = await showIeumDialog<bool>(
                    context: ctx,
                    builder: (dialogCtx) {
                      final dialogTokens = dialogCtx.ieumTokens;
                      final dialogText = Theme.of(dialogCtx).textTheme;
                      return AlertDialog(
                        backgroundColor: dialogTokens.surface,
                        title: Text(
                          l10n.tutorNewChatConfirmTitle,
                          style: dialogText.titleMedium,
                        ),
                        content: Text(
                          l10n.tutorNewChatConfirmBody,
                          style: dialogText.bodyMedium,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(false),
                            child: Text(l10n.tutorCancelCta),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: dialogTokens.dangerFill,
                              foregroundColor: dialogTokens.onDangerFill,
                            ),
                            child: Text(l10n.tutorNewChatConfirmCta),
                          ),
                        ],
                      );
                    },
                  );
                  if (confirmed == true) {
                    onConfirmClearChat();
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    ),
  ).whenComplete(customCtrl.dispose);
}
