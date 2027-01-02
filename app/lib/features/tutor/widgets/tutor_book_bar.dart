import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/tutor/tutor_book_context.dart';

class TutorBookBar extends ConsumerWidget {
  const TutorBookBar({
    super.key,
    required this.l10n,
    required this.selectedBook,
    required this.onSelectBook,
  });

  static const double _barMinHeight = 40;
  static const double _iconSize = 18;
  static const double _clearIconSize = 18;

  final IeumL10n l10n;
  final SelectedTutorBook? selectedBook;
  final ValueChanged<SelectedTutorBook?> onSelectBook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = selectedBook != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xs,
      ),
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: IeumElevation.subtle,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.tutorBookSelectLabel,
              child: Material(
                color: isSelected ? tokens.secondaryAction : tokens.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  side: BorderSide(
                    color: isSelected
                        ? tokens.secondaryActionBorder
                        : tokens.border,
                  ),
                ),
                child: InkWell(
                  onTap: () => _openPickerSheet(context, ref),
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: _barMinHeight),
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.mMinus,
                      vertical: IeumSpace.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: _iconSize,
                          color: isSelected
                              ? tokens.onSecondaryAction
                              : tokens.primaryAction,
                        ),
                        const SizedBox(width: IeumSpace.xs),
                        Expanded(
                          child: Text(
                            isSelected
                                ? l10n
                                    .tutorBookActivePrefix(selectedBook!.title)
                                : l10n.tutorBookSelectLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              color: isSelected
                                  ? tokens.onSecondaryAction
                                  : tokens.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: _iconSize,
                          color: isSelected
                              ? tokens.onSecondaryAction
                              : tokens.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (isSelected) ...[
            const SizedBox(width: IeumSpace.xs),
            Semantics(
              button: true,
              label: l10n.tutorBookClearLabel,
              child: InkWell(
                onTap: () => onSelectBook(null),
                borderRadius: BorderRadius.circular(IeumRadius.pill),
                child: SizedBox(
                  width: _barMinHeight,
                  height: _barMinHeight,
                  child: Icon(
                    Icons.close_rounded,
                    size: _clearIconSize,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openPickerSheet(BuildContext context, WidgetRef ref) async {
    final contentState = ref.read(contentControllerProvider);
    final auth = ref.read(authProvider);
    final mergedBySlug = <String, ContentBook>{
      for (final meta in contentState.downloaded.values)
        meta.book.slug: meta.book,
      for (final book in contentState.catalog) book.slug: book,
    };
    final books = filterAccessibleBooksForUser(
      mergedBySlug.values.toList(growable: false),
      auth.userId,
    )..sort((a, b) => a.title.compareTo(b.title));

    await showIeumSheet<void>(
      context: context,
      builder: (sheetCtx) {
        final tokens = sheetCtx.ieumTokens;
        final textTheme = Theme.of(sheetCtx).textTheme;
        return Padding(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.tutorBookSheetTitle, style: textTheme.titleMedium),
              const SizedBox(height: IeumSpace.xxs),
              Text(
                l10n.tutorBookSheetSubtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              if (books.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(IeumSpace.m),
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.m),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tutorBookEmptyTitle,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: IeumSpace.xs),
                      Text(
                        l10n.tutorBookEmptyBody,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: books.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: IeumSpace.xs),
                    itemBuilder: (_, idx) {
                      final book = books[idx];
                      final active = selectedBook?.slug == book.slug;
                      return Material(
                        color: active ? tokens.secondaryAction : tokens.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(IeumRadius.m),
                          side: BorderSide(
                            color: active
                                ? tokens.secondaryActionBorder
                                : tokens.border,
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            book.title,
                            style: textTheme.titleSmall?.copyWith(
                              color: active
                                  ? tokens.onSecondaryAction
                                  : tokens.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${book.isPrivate ? l10n.tutorBookPrivateBadge : l10n.tutorBookPublicBadge} • ${book.level.toUpperCase()}',
                            style: textTheme.bodySmall?.copyWith(
                              color: active
                                  ? tokens.onSecondaryAction
                                  : tokens.textSecondary,
                            ),
                          ),
                          trailing: active
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: tokens.onSecondaryAction,
                                )
                              : null,
                          onTap: () {
                            onSelectBook(
                              SelectedTutorBook(
                                slug: book.slug,
                                title: book.title,
                                visibility: book.visibility,
                                ownerId: book.ownerId,
                              ),
                            );
                            Navigator.of(sheetCtx).pop();
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
