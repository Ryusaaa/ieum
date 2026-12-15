import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const double _avatarSize = 120;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Avatar'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetCatalog.resolve('characters.avatar_preset_01'),
                width: _avatarSize,
                height: _avatarSize,
              ),
              const SizedBox(height: IeumSpacing.md),
              Text('Preset Avatar 01', style: textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
