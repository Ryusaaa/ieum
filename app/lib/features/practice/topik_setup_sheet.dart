import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/state/topik_controller.dart';

class TopikSetupSheet extends StatefulWidget {
  const TopikSetupSheet({
    super.key,
    required this.initialConfig,
    required this.downloadedBooks,
    required this.onStart,
  });

  final TopikSessionConfig initialConfig;
  final List<ContentBook> downloadedBooks;
  final ValueChanged<TopikSessionConfig> onStart;

  @override
  State<TopikSetupSheet> createState() => _TopikSetupSheetState();
}

class _TopikSetupSheetState extends State<TopikSetupSheet> {
  static const List<int> _practiceCounts = [5, 10, 20, 40];

  late TopikSessionConfig _draft;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialConfig;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final format = _draft.format;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            IeumSpace.m,
            IeumSpace.s,
            IeumSpace.m,
            IeumSpace.l,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.border,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: IeumSpace.m),
              Text(
                'Atur Sesi TOPIK',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: IeumSpace.s),
              _buildSectionLabel(textTheme, 'Preset Cepat'),
              const SizedBox(height: IeumSpace.xs),
              Wrap(
                spacing: IeumSpace.s,
                runSpacing: IeumSpace.xs,
                children: [
                  _buildChip(
                    tokens: tokens,
                    label: 'Latihan 5 Soal',
                    selected: !_draft.isSimulation && _draft.questionCount == 5,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(
                        mode: TopikPracticeMode.practice,
                        questionCount: 5,
                        instantFeedback: true,
                      ),
                    ),
                  ),
                  _buildChip(
                    tokens: tokens,
                    label: 'Simulasi TOPIK I',
                    selected: _draft.isSimulation &&
                        _draft.tier == TopikExamTier.topik1,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(
                        tier: TopikExamTier.topik1,
                        mode: TopikPracticeMode.simulation,
                        clearSection: true,
                      ),
                    ),
                  ),
                  _buildChip(
                    tokens: tokens,
                    label: 'Simulasi TOPIK II',
                    selected: _draft.isSimulation &&
                        _draft.tier == TopikExamTier.topik2,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(
                        tier: TopikExamTier.topik2,
                        mode: TopikPracticeMode.simulation,
                        clearSection: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: IeumSpace.m),
              _buildSectionLabel(textTheme, '1. Jenis Ujian'),
              const SizedBox(height: IeumSpace.xs),
              Wrap(
                spacing: IeumSpace.s,
                runSpacing: IeumSpace.s,
                children: [
                  for (final tier in TopikExamTier.values)
                    _buildChip(
                      tokens: tokens,
                      label: tier.label,
                      selected: _draft.tier == tier,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(tier: tier),
                      ),
                    ),
                  for (final scheme in TopikExamScheme.values)
                    _buildChip(
                      tokens: tokens,
                      label: scheme.label,
                      selected: _draft.scheme == scheme,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(scheme: scheme),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: IeumSpace.m),
              _buildSectionLabel(textTheme, '2. Mode'),
              const SizedBox(height: IeumSpace.xs),
              Row(
                children: [
                  Expanded(
                    child: _buildModeCard(
                      tokens: tokens,
                      textTheme: textTheme,
                      title: 'Latihan',
                      subtitle: 'Boleh jeda, umpan balik & timer opsional',
                      selected: !_draft.isSimulation,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          mode: TopikPracticeMode.practice,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: IeumSpace.s),
                  Expanded(
                    child: _buildModeCard(
                      tokens: tokens,
                      textTheme: textTheme,
                      title: 'Simulasi',
                      subtitle:
                          'Timer ${format.totalDurationMinutes} mnt, tanpa umpan balik sampai selesai',
                      selected: _draft.isSimulation,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          mode: TopikPracticeMode.simulation,
                          clearSection: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: IeumSpace.m),
              PressableBlock(
                onTap: () => setState(() => _showAdvanced = !_showAdvanced),
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Opsi Lanjutan',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(
                      _showAdvanced
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: tokens.textPrimary,
                    ),
                  ],
                ),
              ),
              if (_showAdvanced) ...[
                if (!_draft.isSimulation) ...[
                  const SizedBox(height: IeumSpace.s),
                  Wrap(
                    spacing: IeumSpace.s,
                    runSpacing: IeumSpace.xs,
                    children: [
                      _buildChip(
                        tokens: tokens,
                        label: _draft.instantFeedback
                            ? 'Umpan balik langsung: Aktif'
                            : 'Umpan balik langsung: Mati',
                        selected: _draft.instantFeedback,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            instantFeedback: !_draft.instantFeedback,
                          ),
                        ),
                      ),
                      _buildChip(
                        tokens: tokens,
                        label: _draft.timerEnabled
                            ? 'Timer: Aktif'
                            : 'Timer: Mati',
                        selected: _draft.timerEnabled,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            timerEnabled: !_draft.timerEnabled,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: IeumSpace.m),
                _buildSectionLabel(textTheme, '3. Bagian'),
                const SizedBox(height: IeumSpace.xs),
                Wrap(
                  spacing: IeumSpace.s,
                  runSpacing: IeumSpace.s,
                  children: [
                    _buildChip(
                      tokens: tokens,
                      label: 'Semua (${format.sections.length})',
                      selected: _draft.selectedSection == null,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(clearSection: true),
                      ),
                    ),
                    for (final spec in format.sections)
                      _buildChip(
                        tokens: tokens,
                        label: _sectionKoreanLabel(spec.section),
                        selected: _draft.selectedSection == spec.section,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(
                            selectedSection: spec.section,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: IeumSpace.m),
                _buildSectionLabel(textTheme, '4. Sumber Buku'),
                const SizedBox(height: IeumSpace.xs),
                Wrap(
                  spacing: IeumSpace.s,
                  runSpacing: IeumSpace.s,
                  children: [
                    _buildChip(
                      tokens: tokens,
                      label:
                          'Semua Buku Terunduh (${widget.downloadedBooks.length})',
                      selected: _draft.bookSlug ==
                          TopikSessionConfig.allDownloadedBooksSlug,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          bookSlug: TopikSessionConfig.allDownloadedBooksSlug,
                        ),
                      ),
                    ),
                    _buildChip(
                      tokens: tokens,
                      label: 'Bawaan Ieum',
                      selected:
                          _draft.bookSlug == TopikSessionConfig.builtInBookSlug,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          bookSlug: TopikSessionConfig.builtInBookSlug,
                        ),
                      ),
                    ),
                    for (final book in widget.downloadedBooks)
                      _buildChip(
                        tokens: tokens,
                        label: book.title,
                        selected: _draft.bookSlug == book.slug,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(bookSlug: book.slug),
                        ),
                      ),
                  ],
                ),
                if (!_draft.isSimulation) ...[
                  const SizedBox(height: IeumSpace.m),
                  _buildSectionLabel(textTheme, '5. Jumlah Soal'),
                  const SizedBox(height: IeumSpace.xs),
                  Wrap(
                    spacing: IeumSpace.s,
                    runSpacing: IeumSpace.s,
                    children: [
                      for (final count in _practiceCounts)
                        _buildChip(
                          tokens: tokens,
                          label: '$count soal',
                          selected: _draft.questionCount == count,
                          onTap: () => setState(
                            () =>
                                _draft = _draft.copyWith(questionCount: count),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
              const SizedBox(height: IeumSpace.l),
              VoxelButton(
                label: 'Mulai',
                leading: const Icon(Icons.play_arrow_rounded, size: 18),
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: () {
                  IeumFeedback.play(FeedbackType.open);
                  widget.onStart(_draft);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(TextTheme textTheme, String text) {
    return Text(
      text,
      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _buildChip({
    required IeumThemeTokens tokens,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      onTap: onTap,
      feedbackType: FeedbackType.tab,
      backgroundColor: selected ? tokens.secondaryAction : tokens.surfaceMuted,
      borderColor: selected ? tokens.secondaryActionBorder : tokens.border,
      borderRadius: IeumRadius.s,
      shadowDepth: selected ? IeumElevation.subtle : IeumElevation.none,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.s,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: IeumTypography.captionSize,
          fontWeight: FontWeight.w700,
          color: selected ? tokens.onSecondaryAction : tokens.textPrimary,
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      onTap: onTap,
      feedbackType: FeedbackType.tab,
      backgroundColor: selected ? tokens.surface : tokens.surfaceMuted,
      borderColor: selected ? tokens.primaryAction : tokens.border,
      borderRadius: IeumRadius.m,
      shadowDepth: selected ? IeumElevation.subtle : IeumElevation.none,
      padding: const EdgeInsets.all(IeumSpace.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 18,
                color: selected ? tokens.primaryAction : tokens.textSecondary,
              ),
              const SizedBox(width: IeumSpace.xs),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }

  String _sectionKoreanLabel(TopikSection section) => switch (section) {
        TopikSection.listening => '듣기 (Listening)',
        TopikSection.reading => '읽기 (Reading)',
        TopikSection.writing => '쓰기 (Writing)',
      };
}
