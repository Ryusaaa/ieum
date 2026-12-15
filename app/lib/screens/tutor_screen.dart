import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/tutor_controller.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class TutorScreen extends ConsumerStatefulWidget {
  const TutorScreen({super.key});

  @override
  ConsumerState<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends ConsumerState<TutorScreen> {
  static const double _avatarSize = 48;
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tutorState = ref.watch(tutorProvider);
    final textTheme = Theme.of(context).textTheme;
    final avatarAsset = tutorState.isStreaming
        ? 'characters.tutor_ieum_neutral'
        : 'characters.tutor_ieum_happy';

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tutor 이음'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Column(
        children: [
          ListTile(
            leading: Image.asset(
              AssetCatalog.resolve(avatarAsset),
              width: _avatarSize,
              height: _avatarSize,
            ),
            title: Text('Tutor Ieum', style: textTheme.titleMedium),
            subtitle: Text(
              tutorState.isStreaming
                  ? 'Sedang mengetik...'
                  : 'Siap membantu persiapan TOPIK',
              style: textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: tutorState.messages.isEmpty
                ? Center(
                    child: Image.asset(
                      AssetCatalog.resolve(
                          'world.learning_objects.tutor_chat_bubble'),
                      width: _avatarSize * 2,
                      height: _avatarSize * 2,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(IeumSpacing.md),
                    itemCount: tutorState.messages.length,
                    itemBuilder: (_, idx) {
                      final msg = tutorState.messages[idx];
                      return Align(
                        alignment: msg.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(IeumSpacing.sm),
                            child: Text(msg.text, style: textTheme.bodyMedium),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(IeumSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                        hintText: 'Tanya kosakata atau tata bahasa...'),
                  ),
                ),
                const SizedBox(width: IeumSpacing.sm),
                FilledButton(
                  onPressed: tutorState.isStreaming ? null : _submit,
                  child: const Text('Kirim'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final text = _inputController.text;
    _inputController.clear();
    ref.read(tutorProvider.notifier).sendMessage(text);
  }
}
