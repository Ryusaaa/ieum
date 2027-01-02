import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/models/profile_models.dart';

PreferredLanguage resolveLanguageFromLocale(Locale? locale) {
  final code = locale?.languageCode.toLowerCase().trim() ?? '';
  if (code == 'ko') {
    return PreferredLanguage.ko;
  }
  if (code == 'id' || code == 'in') {
    return PreferredLanguage.id;
  }
  return PreferredLanguage.en;
}

final deviceLocaleProvider = Provider<Locale>(
  (_) => WidgetsBinding.instance.platformDispatcher.locale,
);
