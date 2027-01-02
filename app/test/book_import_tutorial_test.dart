import 'dart:ui' show Locale;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/content/book_import_template.dart';
import 'package:ieum_app/features/content/book_import_tutorial_dialog.dart';
import 'package:ieum_app/features/content/content_import_sheet.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  testWidgets(
      'Import tutorial appears on first open, skips second auto-show, and reopens manually',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () => showContentImportUploadSheet(context, ref),
                child: const Text('OPEN_IMPORT'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('OPEN_IMPORT'));
    await tester.pumpAndSettle();

    expect(find.text('Panduan Impor File'), findsOneWidget);
    final closeBtn = find.byKey(const ValueKey('import_tutorial_close_btn'));
    await tester.ensureVisible(closeBtn);
    await tester.tap(closeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Panduan Impor File'), findsNothing);

    Navigator.of(tester.element(find.text('Impor Buku'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN_IMPORT'));
    await tester.pumpAndSettle();
    expect(find.text('Panduan Impor File'), findsNothing);

    final reopenBtn = find.byKey(const ValueKey('import_tutorial_reopen_btn'));
    await tester.ensureVisible(reopenBtn);
    await tester.tap(reopenBtn);
    await tester.pumpAndSettle();
    expect(find.text('Panduan Impor File'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Tutorial downloads template .md via saver provider and fills example into editor',
      (tester) async {
    String? savedFilename;
    String? savedContent;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookImportTemplateSaverProvider.overrideWithValue(
            (filename, content) async {
              savedFilename = filename;
              savedContent = content;
              return '/docs/$filename';
            },
          ),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () => showContentImportUploadSheet(context, ref),
                child: const Text('OPEN_IMPORT'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('OPEN_IMPORT'));
    await tester.pumpAndSettle();

    final downloadBtn =
        find.byKey(const ValueKey('import_tutorial_download_template_btn'));
    await tester.ensureVisible(downloadBtn);
    await tester.tap(downloadBtn);
    await tester.pumpAndSettle();

    expect(savedFilename, bookImportTemplateFilename);
    expect(savedContent, contains('# Bab 1: Kosakata Sehari-hari'));
    expect(savedContent, contains('Pola:'));
    expect(savedContent, contains('Kunci: 1'));
    expect(
      find.text('Template tersimpan: /docs/ieum_book_template.md'),
      findsOneWidget,
    );

    final useBtn =
        find.byKey(const ValueKey('import_tutorial_use_template_btn'));
    await tester.ensureVisible(useBtn);
    await tester.tap(useBtn);
    await tester.pumpAndSettle();

    expect(find.text('Panduan Impor File'), findsNothing);
    expect(
      find.textContaining('# Bab 1: Kosakata Sehari-hari'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Tutorial dialog renders cleanly at 360px width and 1.5x text scale',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ElevatedButton(
                  onPressed: () => showBookImportTutorialDialog(
                    context: context,
                    ref: ref,
                  ),
                  child: const Text('OPEN_TUTORIAL'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('OPEN_TUTORIAL'));
    await tester.pumpAndSettle();

    expect(find.text('Panduan Impor File'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
