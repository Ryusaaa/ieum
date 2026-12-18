import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_popup_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class ContentBookStudyScreen extends ConsumerStatefulWidget {
  const ContentBookStudyScreen({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  ConsumerState<ContentBookStudyScreen> createState() =>
      _ContentBookStudyScreenState();
}

class _ContentBookStudyScreenState
    extends ConsumerState<ContentBookStudyScreen> {
  List<ContentItem> _items = const [];
  bool _loading = true;
  int _index = 0;
  bool _showMeaning = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final loaded = await ref
        .read(contentControllerProvider.notifier)
        .loadOfflineItems(widget.slug);
    if (!mounted) {
      return;
    }
    setState(() {
      _items = loaded;
      _loading = false;
      _index = 0;
      _showMeaning = false;
    });
  }

  void _speak(String text, {double rate = 1.0}) {
    if (text.trim().isEmpty) {
      return;
    }
    ref.read(voiceOverProvider).speakKorean(text, rate: rate);
  }

  Future<void> _finishSession(String bookTitle, IeumL10n l10n) async {
    IeumFeedback.play(FeedbackType.complete);
    await showIeumPopupDialog<void>(
      context: context,
      icon: Icons.emoji_events_outlined,
      badgeLabel: l10n.contentAvailableOffline,
      title: l10n.contentStudyDoneTitle,
      body: Text(l10n.contentStudyDoneBody(bookTitle, _items.length)),
      primaryLabel: l10n.contentStudyBackToLibrary,
      onPrimary: () {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(IeumRoutes.contentLibrary);
        }
      },
    );
  }

  String _resolveBookTitle(ContentLibraryState state) {
    final downloaded = state.downloaded[widget.slug];
    if (downloaded != null && downloaded.book.title.isNotEmpty) {
      return downloaded.book.title;
    }
    for (final book in state.catalog) {
      if (book.slug == widget.slug) {
        return book.title;
      }
    }
    return widget.slug;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final contentState = ref.watch(contentControllerProvider);
    final textTheme = Theme.of(context).textTheme;
    final bookTitle = _resolveBookTitle(contentState);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, tokens, l10n, textTheme, bookTitle),
              const SizedBox(height: IeumSpace.m),
              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_items.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.contentStudyEmpty,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.contentStudyItemCounter(_index + 1, _items.length),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_items[_index].chapter.isNotEmpty)
                      Text(
                        _items[_index].chapter,
                        style: textTheme.bodySmall,
                      ),
                  ],
                ),
                const SizedBox(height: IeumSpace.xs),
                BlockProgress(
                  value: (_index + 1) / _items.length,
                  totalBlocks: _items.length.clamp(1, 10),
                  height: IeumSpace.s,
                  fillColor: IeumColors.moss,
                ),
                const SizedBox(height: IeumSpace.m),
                Expanded(
                  child: SingleChildScrollView(
                    child: _buildItemBody(
                      tokens,
                      l10n,
                      textTheme,
                      _items[_index],
                    ),
                  ),
                ),
                const SizedBox(height: IeumSpace.m),
                _buildFooterNav(l10n, bookTitle),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    String bookTitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.bannerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        children: [
          PressableBlock(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(IeumRoutes.contentLibrary);
              }
            },
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            shadowColor: IeumColors.inkDeep,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.prevButton,
            child: Icon(
              Icons.arrow_back_rounded,
              color: tokens.onBannerPrimary,
              size: IeumSpace.l,
            ),
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bookTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.onBannerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.contentAvailableOffline,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.onBannerAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemBody(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentItem item,
  ) {
    return switch (item.type) {
      'kartu_kosakata' => _buildVocabCard(tokens, l10n, textTheme, item),
      'soal_tata_bahasa' => _buildGrammarCard(tokens, l10n, textTheme, item),
      'teks_bacaan' => _buildReadingCard(tokens, l10n, textTheme, item),
      _ => _buildVocabCard(tokens, l10n, textTheme, item),
    };
  }

  Widget _buildVocabCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentItem item,
  ) {
    final romanization = item.payload['romanization'] as String? ?? '';
    final example = item.payload['example'] as String? ?? '';

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.contentVocabCardLabel,
            style: textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Text(
            item.koreanText,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontSize: IeumTypography.flashcardSize,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          if (romanization.isNotEmpty) ...[
            const SizedBox(height: IeumSpace.xs),
            Text(
              romanization,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: IeumSpace.m),
          Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: l10n.playVoiceOver,
                  variant: VoxelButtonVariant.surface,
                  expand: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.sPlus,
                  ),
                  leading: Icon(
                    Icons.volume_up_rounded,
                    size: IeumSpace.m,
                    color: tokens.textPrimary,
                  ),
                  onTap: () => _speak(item.koreanText),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              VoxelButton(
                label: l10n.slowRate,
                variant: VoxelButtonVariant.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.sPlus,
                ),
                onTap: () => _speak(item.koreanText, rate: 0.75),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: _showMeaning ? l10n.contentHideMeaning : l10n.showMeaning,
            variant: VoxelButtonVariant.secondary,
            expand: true,
            onTap: () => setState(() => _showMeaning = !_showMeaning),
          ),
          if (_showMeaning) ...[
            const SizedBox(height: IeumSpace.m),
            Container(
              padding: const EdgeInsets.all(IeumSpace.m),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(
                  color: tokens.border,
                  width: IeumElevation.subtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.secondaryText,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  if (example.isNotEmpty) ...[
                    const SizedBox(height: IeumSpace.s),
                    Text(
                      example,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrammarCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentItem item,
  ) {
    final example = item.payload['example'] as String? ?? '';

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.contentGrammarPatternLabel,
            style: textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          Text(
            item.koreanText,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Text(
            l10n.explanationLabel,
            style: textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            item.secondaryText,
            style: textTheme.bodyMedium?.copyWith(color: tokens.textPrimary),
          ),
          if (example.isNotEmpty) ...[
            const SizedBox(height: IeumSpace.m),
            Container(
              padding: const EdgeInsets.all(IeumSpace.m),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(
                  color: tokens.border,
                  width: IeumElevation.subtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.grammarSampleLabel,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Text(example, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: l10n.playVoiceOver,
            variant: VoxelButtonVariant.surface,
            expand: true,
            leading: Icon(
              Icons.volume_up_rounded,
              size: IeumSpace.m,
              color: tokens.textPrimary,
            ),
            onTap: () => _speak(
              example.isNotEmpty ? example : item.koreanText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentItem item,
  ) {
    final spokenText =
        item.secondaryText.isNotEmpty ? item.secondaryText : item.koreanText;

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.contentReadingPassageLabel,
            style: textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          if (item.koreanText.isNotEmpty) ...[
            Text(
              item.koreanText,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: IeumSpace.m),
          ],
          Text(
            item.secondaryText,
            style: textTheme.bodyLarge?.copyWith(
              color: tokens.textPrimary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: l10n.playVoiceOver,
                  variant: VoxelButtonVariant.surface,
                  expand: true,
                  leading: Icon(
                    Icons.volume_up_rounded,
                    size: IeumSpace.m,
                    color: tokens.textPrimary,
                  ),
                  onTap: () => _speak(spokenText),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              VoxelButton(
                label: l10n.slowRate,
                variant: VoxelButtonVariant.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.m,
                ),
                onTap: () => _speak(spokenText, rate: 0.75),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterNav(IeumL10n l10n, String bookTitle) {
    final isFirst = _index <= 0;
    final isLast = _index >= _items.length - 1;
    return Row(
      children: [
        Expanded(
          child: VoxelButton(
            label: l10n.prevButton,
            variant: VoxelButtonVariant.surface,
            expand: true,
            onTap: isFirst
                ? null
                : () => setState(() {
                      _index -= 1;
                      _showMeaning = false;
                    }),
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: VoxelButton(
            label: isLast ? l10n.contentStudyFinishCta : l10n.nextButton,
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: isLast
                ? () => _finishSession(bookTitle, l10n)
                : () => setState(() {
                      _index += 1;
                      _showMeaning = false;
                    }),
          ),
        ),
      ],
    );
  }
}
