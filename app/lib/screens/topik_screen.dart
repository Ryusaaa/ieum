import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class TopikScreen extends StatefulWidget {
  const TopikScreen({super.key});

  @override
  State<TopikScreen> createState() => _TopikScreenState();
}

class _TopikScreenState extends State<TopikScreen> {
  static const int _initialSeconds = 300;
  static const double _iconSize = 56;

  final Map<String, int> _answers = {};
  int _remainingSeconds = _initialSeconds;
  bool _submitted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0 && !_submitted) {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questions = TopikCatalog.sampleQuestions;
    final textTheme = Theme.of(context).textTheme;
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final score = TopikCatalog.scoreAnswers(questions, _answers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Latihan TOPIK'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IeumSpacing.md),
            child: Center(child: Text('$minutes:$seconds')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpacing.md),
        children: [
          Row(
            children: [
              Image.asset(
                AssetCatalog.resolve('world.topik_objects.topik_timer_target'),
                width: _iconSize,
                height: _iconSize,
              ),
              const SizedBox(width: IeumSpacing.sm),
              Text(
                _submitted
                    ? 'Skor: $score / ${questions.length}'
                    : 'Simulasi Ringan TOPIK',
                style: textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: IeumSpacing.md),
          ...questions.map(
            (q) => Card(
              child: Padding(
                padding: const EdgeInsets.all(IeumSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${q.section.label}: ${q.prompt}',
                        style: textTheme.bodyMedium),
                    const SizedBox(height: IeumSpacing.sm),
                    Wrap(
                      spacing: IeumSpacing.sm,
                      children: List.generate(q.options.length, (idx) {
                        final selected = _answers[q.id] == idx;
                        return ChoiceChip(
                          selected: selected,
                          label: Text(q.options[idx]),
                          onSelected: _submitted
                              ? null
                              : (_) => setState(() => _answers[q.id] = idx),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: IeumSpacing.md),
          FilledButton(
            onPressed:
                _submitted ? null : () => setState(() => _submitted = true),
            child: const Text('Selesai Simulasi'),
          ),
        ],
      ),
    );
  }
}
