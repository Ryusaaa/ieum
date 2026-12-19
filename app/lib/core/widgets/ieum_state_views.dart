import 'package:flutter/material.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';

class IeumLoadingSkeleton extends StatelessWidget {
  const IeumLoadingSkeleton({
    super.key,
    this.itemCount = 3,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < itemCount; i++) ...[
          if (i > 0) const SizedBox(height: IeumSpace.s),
          Container(
            height: 76,
            padding: const EdgeInsets.all(IeumSpace.m),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140,
                  height: IeumSpace.sPlus,
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.xs),
                  ),
                ),
                const SizedBox(height: IeumSpace.xs),
                Container(
                  width: 220,
                  height: IeumSpace.s,
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.xs),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class IeumEmptyState extends StatelessWidget {
  const IeumEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.assetId = 'ui.icon.menu_library',
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String assetId;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AssetCatalog.resolve(assetId),
            width: 64,
            height: 64,
            cacheWidth: 128,
            cacheHeight: 128,
          ),
          const SizedBox(height: IeumSpace.m),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: IeumSpace.m),
            VoxelButton(
              label: actionLabel!,
              variant: VoxelButtonVariant.primary,
              expand: true,
              onTap: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class IeumErrorState extends StatelessWidget {
  const IeumErrorState({
    super.key,
    required this.title,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.l),
      borderColor: tokens.dangerBorder,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: IeumSpace.xl,
            color: tokens.dangerText,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: retryLabel,
            variant: VoxelButtonVariant.secondary,
            expand: true,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

class IeumOfflineBanner extends StatelessWidget {
  const IeumOfflineBanner({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.s,
      ),
      decoration: BoxDecoration(
        color: tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: IeumSpace.m,
            color: tokens.textSecondary,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
