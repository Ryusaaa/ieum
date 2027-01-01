import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_popup_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_import_controller.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_import_sheet.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class ContentLibraryScreen extends ConsumerStatefulWidget {
  const ContentLibraryScreen({super.key});

  @override
  ConsumerState<ContentLibraryScreen> createState() =>
      _ContentLibraryScreenState();
}

class _ContentLibraryScreenState extends ConsumerState<ContentLibraryScreen> {
  static const List<int> _storageOptionsMb = [10, 50, 100, 200];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final current = ref.read(contentControllerProvider);
      if (!current.isLoading && current.catalog.isEmpty) {
        ref.read(contentControllerProvider.notifier).refreshCatalog();
      }
      ref.read(contentImportControllerProvider.notifier).refreshJobs();
    });
  }

  Future<void> _openStorageLimitDialog(
    IeumL10n l10n,
    ContentStorageUsage usage,
  ) async {
    final currentMb = (usage.limitBytes / (1024 * 1024)).round();
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;

    final chosenMb = await showIeumPopupDialog<int>(
      context: context,
      icon: Icons.storage_rounded,
      title: l10n.contentStorageLimitTitle,
      secondaryLabel: l10n.contentCancelCta,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.contentStorageLimitSubtitle, style: textTheme.bodySmall),
          const SizedBox(height: IeumSpace.m),
          for (final mb in _storageOptionsMb) ...[
            PressableBlock(
              onTap: () => Navigator.of(context).pop(mb),
              feedbackType: FeedbackType.toggle,
              backgroundColor: mb == currentMb
                  ? tokens.secondaryAction
                  : tokens.surfaceMuted,
              borderColor: mb == currentMb
                  ? tokens.secondaryActionBorder
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.sPlus,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$mb MB',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: mb == currentMb
                          ? tokens.onSecondaryAction
                          : tokens.textPrimary,
                    ),
                  ),
                  if (mb == currentMb)
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: IeumSpace.m,
                      color: tokens.onSecondaryAction,
                    ),
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.xs),
          ],
        ],
      ),
    );

    if (chosenMb != null && mounted) {
      await ref
          .read(contentControllerProvider.notifier)
          .setStorageLimitMb(chosenMb);
    }
  }

  Future<void> _confirmAndDownload(
    ContentBook book,
    IeumL10n l10n,
    bool isOffline,
  ) async {
    if (isOffline) {
      await showIeumPopupDialog<void>(
        context: context,
        icon: Icons.cloud_off_rounded,
        badgeLabel: l10n.contentOfflineBadge,
        title: l10n.contentNeedInternetTitle,
        body: Text(l10n.contentNeedInternetBody),
        primaryLabel: l10n.contentCloseCta,
      );
      return;
    }

    final sizeLabel = formatByteSize(book.payloadBytes);
    await showIeumPopupDialog<void>(
      context: context,
      icon: Icons.download_rounded,
      badgeLabel: sizeLabel,
      title: l10n.contentDownloadPreviewTitle,
      body: Text(l10n.contentDownloadPreviewBody(book.title, sizeLabel)),
      secondaryLabel: l10n.contentCancelCta,
      primaryLabel: l10n.contentDownloadCta,
      onPrimary: () => _runDownload(book, l10n),
    );
  }

  Future<void> _runDownload(ContentBook book, IeumL10n l10n) async {
    await ref.read(contentControllerProvider.notifier).downloadBook(book);
    if (!mounted) {
      return;
    }
    final latest = ref.read(contentControllerProvider);
    if (!latest.isDownloadedComplete(book.slug)) {
      return;
    }
    IeumFeedback.play(FeedbackType.complete);
    await showIeumPopupDialog<void>(
      context: context,
      icon: Icons.check_circle_outline_rounded,
      badgeLabel: l10n.contentAvailableOffline,
      title: l10n.contentDownloadDoneTitle,
      body: Text(l10n.contentDownloadDoneBody(book.title)),
      secondaryLabel: l10n.contentCloseCta,
      primaryLabel: l10n.contentOpenNowCta,
      onPrimary: () {
        if (mounted) {
          context.push(IeumRoutes.contentBookStudyPath(book.slug));
        }
      },
    );
  }

  Future<void> _confirmDelete(ContentBook book, IeumL10n l10n) async {
    await showIeumPopupDialog<void>(
      context: context,
      icon: Icons.delete_outline_rounded,
      title: l10n.contentDeleteConfirmTitle,
      body: Text(l10n.contentDeleteConfirmBody(book.title)),
      secondaryLabel: l10n.contentCancelCta,
      primaryLabel: l10n.contentDeleteBookCta,
      onPrimary: () {
        ref.read(contentControllerProvider.notifier).deleteBook(book.slug);
      },
    );
  }

  Future<void> _openAudioDevDialog(IeumL10n l10n) async {
    await showIeumPopupDialog<void>(
      context: context,
      icon: Icons.headphones_rounded,
      badgeLabel: l10n.contentAudioDevTitle,
      title: l10n.contentFeatureInDevTitle,
      body: Text(l10n.contentFeatureInDevBody),
      primaryLabel: l10n.contentCloseCta,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final state = ref.watch(contentControllerProvider);
    final importState = ref.watch(contentImportControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    final books = state.catalog.isNotEmpty
        ? state.catalog
        : state.downloaded.values.map((m) => m.book).toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildHeader(context, tokens, l10n, textTheme, state.storageUsage),
            const SizedBox(height: IeumSpace.m),
            _buildStorageCard(tokens, l10n, textTheme, state),
            if (importState.jobs.isNotEmpty) ...[
              const SizedBox(height: IeumSpace.m),
              for (final job in importState.jobs
                  .where((j) => !j.isPublished && !j.isCancelled)) ...[
                _buildImportJobCard(context, tokens, l10n, textTheme, job),
                const SizedBox(height: IeumSpace.s),
              ],
            ],
            if (state.errorKind == ContentErrorKind.forbidden) ...[
              const SizedBox(height: IeumSpace.m),
              _buildForbiddenBanner(tokens, l10n, textTheme),
            ],
            if (state.errorKind == ContentErrorKind.storageLimitExceeded) ...[
              const SizedBox(height: IeumSpace.m),
              _buildStorageLimitBanner(tokens, l10n, textTheme),
            ],
            if (state.isOffline ||
                state.errorKind == ContentErrorKind.offline) ...[
              const SizedBox(height: IeumSpace.m),
              _buildOfflineBanner(tokens, l10n, textTheme),
            ],
            const SizedBox(height: IeumSpace.m),
            if (state.isLoading && books.isEmpty)
              _buildLoadingCard(tokens, l10n, textTheme)
            else if (books.isEmpty)
              _buildEmptyState(tokens, l10n, textTheme)
            else
              for (var i = 0; i < books.length; i++) ...[
                StaggerIn(
                  index: i,
                  child: _buildBookCard(
                    context: context,
                    tokens: tokens,
                    l10n: l10n,
                    textTheme: textTheme,
                    state: state,
                    book: books[i],
                  ),
                ),
                const SizedBox(height: IeumSpace.sPlus),
              ],
            const SizedBox(height: IeumSpace.s),
            _buildAudioNoteCard(tokens, l10n, textTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentStorageUsage usage,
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
                context.go(IeumRoutes.home);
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
                  l10n.contentLibraryTitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.onBannerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.contentLibrarySubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.onBannerAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          PressableBlock(
            onTap: () => showContentImportUploadSheet(context, ref),
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            shadowColor: IeumColors.inkDeep,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.s,
              vertical: IeumSpace.xsPlus,
            ),
            semanticLabel: l10n.contentImportBookCta,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.upload_file_rounded,
                  color: tokens.onBannerPrimary,
                  size: IeumSpace.m,
                ),
                const SizedBox(width: IeumSpace.xxs),
                Text(
                  l10n.contentImportBookCta,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.onBannerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          PressableBlock(
            onTap: () {
              ref.read(contentControllerProvider.notifier).refreshCatalog();
              ref.read(contentImportControllerProvider.notifier).refreshJobs();
            },
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            shadowColor: IeumColors.inkDeep,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.contentRefreshTooltip,
            child: Icon(
              Icons.refresh_rounded,
              color: tokens.onBannerPrimary,
              size: IeumSpace.l,
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          PressableBlock(
            onTap: () => _openStorageLimitDialog(l10n, usage),
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            shadowColor: IeumColors.inkDeep,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.contentStorageLimitTitle,
            child: Icon(
              Icons.tune_rounded,
              color: tokens.onBannerPrimary,
              size: IeumSpace.l,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentLibraryState state,
  ) {
    final usage = state.storageUsage;
    return PressableBlock(
      onTap: () => _openStorageLimitDialog(l10n, usage),
      padding: const EdgeInsets.all(IeumSpace.m),
      semanticLabel: l10n.contentStorageTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.folder_zip_outlined,
                color: tokens.textPrimary,
                size: IeumSpace.l,
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: Text(
                  l10n.contentStorageTitle,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.isOffline)
                _buildPillBadge(
                  label: l10n.contentOfflineBadge,
                  icon: Icons.cloud_off_rounded,
                  background: tokens.badgeAccent,
                  border: tokens.badgeAccentBorder,
                  foreground: tokens.onBadgeAccent,
                  textTheme: textTheme,
                ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          BlockProgress(
            value: usage.ratio,
            totalBlocks: 10,
            height: IeumSpace.sPlus,
            fillColor: usage.ratio > 0.85 ? IeumColors.clay : IeumColors.moss,
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.contentStorageUsed(
                  formatByteSize(usage.usedBytes),
                  formatByteSize(usage.limitBytes),
                ),
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              Text(
                l10n.contentDownloadedCount(usage.downloadedBookCount),
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForbiddenBanner(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.dangerFill,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.dangerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: tokens.onDangerFill,
            size: IeumSpace.l,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.contentForbiddenTitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.onDangerFill,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(
                  l10n.contentForbiddenBody,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.onDangerFill,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageLimitBanner(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.dangerFill,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.dangerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.disc_full_outlined,
            color: tokens.onDangerFill,
            size: IeumSpace.l,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              l10n.contentStorageLimitExceededBody,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.onDangerFill,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.badgeAccentBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: tokens.textPrimary,
            size: IeumSpace.l,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.contentOfflineBannerTitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(
                  l10n.contentOfflineBannerBody,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.l),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: IeumSpace.xl,
            height: IeumSpace.xl,
            child: CircularProgressIndicator(
              strokeWidth: IeumElevation.raised,
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Text(
            l10n.contentLoadingCatalog,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.l),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: IeumSpace.xxl,
            color: tokens.textSecondary,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(
            l10n.contentEmptyTitle,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            l10n.contentEmptyBody,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: l10n.contentRetryCta,
            variant: VoxelButtonVariant.primary,
            onTap: () =>
                ref.read(contentControllerProvider.notifier).refreshCatalog(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard({
    required BuildContext context,
    required IeumThemeTokens tokens,
    required IeumL10n l10n,
    required TextTheme textTheme,
    required ContentLibraryState state,
    required ContentBook book,
  }) {
    final progress = state.activeDownloads[book.slug];
    final meta = state.downloaded[book.slug];
    final isComplete = state.isDownloadedComplete(book.slug);
    final isDownloading = progress != null && progress.isDownloading;
    final isPartial = !isComplete &&
        !isDownloading &&
        ((progress != null && progress.isPaused) ||
            (meta != null && !meta.isComplete));
    final hasUpdate = isComplete && state.hasUpdateAvailable(book);

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  book.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (book.isPrivate) ...[
                const SizedBox(width: IeumSpace.s),
                _buildPillBadge(
                  label: l10n.contentPrivateBadge,
                  icon: Icons.lock_outline_rounded,
                  background: tokens.badgeAccent,
                  border: tokens.badgeAccentBorder,
                  foreground: tokens.onBadgeAccent,
                  textTheme: textTheme,
                ),
              ],
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          Wrap(
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              _buildPillBadge(
                label: l10n.contentKindLabel(book.kind),
                background: tokens.surfaceMuted,
                border: tokens.border,
                foreground: tokens.textPrimary,
                textTheme: textTheme,
              ),
              _buildPillBadge(
                label: book.level,
                background: tokens.surfaceMuted,
                border: tokens.border,
                foreground: tokens.textPrimary,
                textTheme: textTheme,
              ),
              _buildPillBadge(
                label: l10n.contentItemCount(book.itemCount),
                background: tokens.surfaceMuted,
                border: tokens.border,
                foreground: tokens.textSecondary,
                textTheme: textTheme,
              ),
              _buildPillBadge(
                label: formatByteSize(book.payloadBytes),
                icon: Icons.sd_storage_outlined,
                background: tokens.surfaceMuted,
                border: tokens.border,
                foreground: tokens.textPrimary,
                textTheme: textTheme,
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          if (isDownloading)
            _buildDownloadingSection(tokens, l10n, textTheme, book, progress)
          else if (isPartial)
            _buildPartialSection(
              tokens,
              l10n,
              textTheme,
              book,
              progress,
              meta,
              state.isOffline,
            )
          else if (isComplete)
            _buildDownloadedSection(
              context,
              tokens,
              l10n,
              textTheme,
              book,
              hasUpdate,
              state.isOffline,
            )
          else
            _buildNotDownloadedSection(
              tokens,
              l10n,
              textTheme,
              book,
              state.isOffline,
            ),
        ],
      ),
    );
  }

  Widget _buildDownloadingSection(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentBook book,
    BookDownloadProgress progress,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockProgress(
          value: progress.ratio,
          totalBlocks: 8,
          height: IeumSpace.s,
          fillColor: IeumColors.clay,
        ),
        const SizedBox(height: IeumSpace.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.contentDownloadingProgress(
                  progress.downloadedItems,
                  progress.totalItems,
                ),
                style: textTheme.bodySmall,
              ),
            ),
            VoxelButton(
              label: l10n.contentPauseDownloadCta,
              variant: VoxelButtonVariant.surface,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.xsPlus,
              ),
              onTap: () => ref
                  .read(contentControllerProvider.notifier)
                  .pauseDownload(book.slug),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPartialSection(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentBook book,
    BookDownloadProgress? progress,
    DownloadedBookMeta? meta,
    bool isOffline,
  ) {
    final done = progress?.downloadedItems ?? meta?.downloadedItems ?? 0;
    final total = progress?.totalItems ?? book.itemCount;
    final ratio = total > 0 ? (done / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockProgress(
          value: ratio,
          totalBlocks: 8,
          height: IeumSpace.s,
          fillColor: IeumColors.ochre,
        ),
        const SizedBox(height: IeumSpace.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.contentPausedProgress(done, total),
                style: textTheme.bodySmall,
              ),
            ),
            VoxelButton(
              label: l10n.contentResumeDownloadCta,
              variant: VoxelButtonVariant.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.xsPlus,
              ),
              onTap: () => _confirmAndDownload(book, l10n, isOffline),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDownloadedSection(
    BuildContext context,
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentBook book,
    bool hasUpdate,
    bool isOffline,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPillBadge(
          label: l10n.contentAvailableOffline,
          icon: Icons.check_circle_outline_rounded,
          background: tokens.successFill,
          border: tokens.successBorder,
          foreground: tokens.onSuccessFill,
          textTheme: textTheme,
        ),
        const SizedBox(height: IeumSpace.s),
        Wrap(
          spacing: IeumSpace.s,
          runSpacing: IeumSpace.s,
          children: [
            VoxelButton(
              label: l10n.contentOpenBookCta,
              variant: VoxelButtonVariant.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.s,
              ),
              onTap: () =>
                  context.push(IeumRoutes.contentBookStudyPath(book.slug)),
            ),
            if (hasUpdate)
              VoxelButton(
                label: l10n.contentUpdateBookCta(book.version),
                variant: VoxelButtonVariant.secondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                onTap: () => _confirmAndDownload(book, l10n, isOffline),
              ),
            VoxelButton(
              label: l10n.contentDeleteBookCta,
              variant: VoxelButtonVariant.surface,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.s,
              ),
              onTap: () => _confirmDelete(book, l10n),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotDownloadedSection(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ContentBook book,
    bool isOffline,
  ) {
    if (book.itemCount == 0) {
      return _buildPillBadge(
        label: l10n.contentNoItemsBadge,
        icon: Icons.info_outline_rounded,
        background: tokens.surfaceMuted,
        border: tokens.border,
        foreground: tokens.textSecondary,
        textTheme: textTheme,
      );
    }

    return VoxelButton(
      label: l10n.contentDownloadCta,
      variant: VoxelButtonVariant.primary,
      expand: true,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.sPlus,
      ),
      leading: Icon(
        Icons.download_rounded,
        size: IeumSpace.m,
        color: tokens.onPrimaryAction,
      ),
      onTap: () => _confirmAndDownload(book, l10n, isOffline),
    );
  }

  Widget _buildAudioNoteCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      onTap: () => _openAudioDevDialog(l10n),
      feedbackType: FeedbackType.open,
      backgroundColor: tokens.surfaceMuted,
      padding: const EdgeInsets.all(IeumSpace.m),
      semanticLabel: l10n.contentAudioDevTitle,
      child: Row(
        children: [
          Icon(
            Icons.headphones_rounded,
            color: tokens.textSecondary,
            size: IeumSpace.l,
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.contentAudioDevTitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.contentAudioDevSubtitle,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: tokens.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildPillBadge({
    required String label,
    required Color background,
    required Color border,
    required Color foreground,
    required TextTheme textTheme,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.sPlus,
        vertical: IeumSpace.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(IeumRadius.pill),
        border: Border.all(
          color: border,
          width: IeumElevation.subtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: IeumSpace.mMinus, color: foreground),
            const SizedBox(width: IeumSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportJobCard(
    BuildContext context,
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ImportJob job,
  ) {
    final progressValue = (job.stageProgress / 100.0).clamp(0.0, 1.0);
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      backgroundColor: tokens.surface,
      borderColor: job.isFailed ? tokens.dangerFill : tokens.border,
      borderRadius: IeumRadius.m,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.title.isNotEmpty ? job.title : job.bookSlug,
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _buildPillBadge(
                label: l10n.contentImportStatusLabel(job.status),
                background: job.isFailed
                    ? tokens.dangerFill.withValues(alpha: 0.16)
                    : tokens.surfaceMuted,
                border: job.isFailed ? tokens.dangerFill : tokens.border,
                foreground:
                    job.isFailed ? tokens.dangerText : tokens.textPrimary,
                textTheme: textTheme,
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          if (job.isActive) ...[
            BlockProgress(value: progressValue),
            const SizedBox(height: IeumSpace.xs),
          ],
          if (job.isAwaitingReview) ...[
            Text(
              'OK: ${job.counts.ok} • ${l10n.contentImportStatusLabel('awaiting_review')}: ${job.counts.needsReview}',
              style: textTheme.bodySmall?.copyWith(
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: IeumSpace.s),
          ],
          if (job.isFailed && job.errorCode.isNotEmpty) ...[
            Text(
              job.errorCode,
              style: textTheme.bodySmall?.copyWith(color: tokens.dangerText),
            ),
            const SizedBox(height: IeumSpace.xs),
          ],
          Wrap(
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              if (job.isAwaitingReview) ...[
                if (job.counts.needsReview > 0)
                  PressableBlock(
                    onTap: () =>
                        showContentImportReviewSheet(context, ref, job),
                    backgroundColor: tokens.secondaryAction,
                    borderColor: tokens.secondaryActionBorder,
                    borderRadius: IeumRadius.s,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.s,
                      vertical: IeumSpace.xs,
                    ),
                    child: Text(
                      l10n.contentImportReviewCta,
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.onSecondaryAction,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (job.counts.ok > 0)
                  PressableBlock(
                    onTap: () => ref
                        .read(contentImportControllerProvider.notifier)
                        .publishJob(job.jobId),
                    backgroundColor: tokens.primaryAction,
                    borderColor: tokens.primaryActionBorder,
                    borderRadius: IeumRadius.s,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.s,
                      vertical: IeumSpace.xs,
                    ),
                    child: Text(
                      l10n.contentImportPublishCta,
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.onPrimaryAction,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
              PressableBlock(
                onTap: () => ref
                    .read(contentImportControllerProvider.notifier)
                    .cancelJob(job.jobId),
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xs,
                ),
                child: Text(
                  l10n.contentCancelCta,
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
  }
}
