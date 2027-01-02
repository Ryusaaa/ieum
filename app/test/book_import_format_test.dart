import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/book_import_validator.dart';
import 'package:ieum_app/features/content/content_import_client.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_import_sheet.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedInAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: false,
        userId: 'u-import-test',
        email: 'import@ieum.test',
        accessToken: 'tok-import',
        refreshToken: 'ref-import',
        isLoading: false,
      );
}

class _StubImportClient implements ContentImportClient {
  int uploadCalls = 0;

  @override
  Future<void> cancelImport({
    required String accessToken,
    required String jobId,
  }) async {}

  @override
  Future<ImportJob> getImport({
    required String accessToken,
    required String jobId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<ImportJob>> listImports({required String accessToken}) async {
    return const [];
  }

  @override
  Future<ImportReviewPage> listReviewItems({
    required String accessToken,
    required String jobId,
    int after = 0,
    int limit = 50,
  }) async {
    return ImportReviewPage(
      jobId: jobId,
      items: const [],
      nextAfter: 0,
      hasMore: false,
    );
  }

  @override
  Future<ImportJobCounts> patchReviewItem({
    required String accessToken,
    required String jobId,
    required String itemKey,
    String action = '',
    Map<String, dynamic>? payload,
  }) async {
    return const ImportJobCounts(ok: 0, needsReview: 0, total: 0);
  }

  @override
  Future<ContentBook> publishImport({
    required String accessToken,
    required String jobId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ImportJob> uploadImport({
    required String accessToken,
    required ImportUploadRequest request,
  }) async {
    uploadCalls++;
    return ImportJob(
      jobId: 'job-1',
      ownerId: 'u-import-test',
      bookSlug: 'u_import_test',
      sourceChecksum: 'abc',
      title: request.title,
      kind: request.kind,
      level: request.level,
      rightsBasis: request.rightsBasis,
      status: 'queued',
      stageProgress: 0,
      counts: const ImportJobCounts(ok: 7, needsReview: 0, total: 7),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'Bundled and docs template .md match identically and pass validation with all 4 item types',
      () {
    final bundled = File('assets/templates/ieum_book_template.md');
    final docsCopy = File('../docs/templates/ieum_book_template.md');
    expect(bundled.existsSync(), isTrue);
    expect(docsCopy.existsSync(), isTrue);

    final bundledText = bundled.readAsStringSync();
    expect(bundledText, docsCopy.readAsStringSync());

    final result = BookImportValidator.validateBytes(
      filename: 'ieum_book_template.md',
      bytes: Uint8List.fromList(utf8.encode(bundledText)),
    );
    expect(result.isValid, isTrue);
    expect(result.format, BookImportFormat.markdown);
    expect(result.issues, isEmpty);
    expect(result.countsByType['kartu_kosakata'], 4);
    expect(result.countsByType['soal_tata_bahasa'], 1);
    expect(result.countsByType['soal_pilihan'], 1);
    expect(result.countsByType['teks_bacaan'], 1);
  });

  test('Text-based PDF passes validation while fake .pdf bytes fail on line 1',
      () {
    final pdfRes = BookImportValidator.validateBytes(
      filename: 'korean_notes.pdf',
      bytes: Uint8List.fromList(
        utf8.encode('%PDF-1.4\n1 0 obj\n(안녕하세요)\nendobj\n%%EOF'),
      ),
    );
    expect(pdfRes.isValid, isTrue);
    expect(pdfRes.format, BookImportFormat.pdf);

    final fakeRes = BookImportValidator.validateBytes(
      filename: 'broken.pdf',
      bytes: Uint8List.fromList(utf8.encode('not actually a pdf')),
    );
    expect(fakeRes.isValid, isFalse);
    expect(fakeRes.issues.first.line, 1);
    expect(fakeRes.issues.first.code, BookImportIssueCode.unsupportedFormat);
  });

  test('Markdown and CSV errors report exact 1-based line numbers', () {
    const badVocabMd = '''# Bab 1

| 한국어 | Arti |
|---|---|
| hello | halo |''';
    final vocabRes = BookImportValidator.validateBytes(
      filename: 'vocab.md',
      bytes: Uint8List.fromList(utf8.encode(badVocabMd)),
    );
    expect(vocabRes.isValid, isFalse);
    expect(vocabRes.issues.single.line, 5);
    expect(vocabRes.issues.single.code, BookImportIssueCode.missingHangul);

    const badMcqMd = '''# Bab 1
| 한국어 | Arti |
| 안녕 | halo |

도서관에서 책을 ( ).
1) 읽습니다
2) 먹습니다
3) 봅니다''';
    final mcqRes = BookImportValidator.validateBytes(
      filename: 'mcq.md',
      bytes: Uint8List.fromList(utf8.encode(badMcqMd)),
    );
    expect(mcqRes.isValid, isFalse);
    expect(
      mcqRes.issues
          .where((i) => i.code == BookImportIssueCode.incompleteChoices)
          .single
          .line,
      5,
    );
    expect(
      mcqRes.issues
          .where((i) => i.code == BookImportIssueCode.missingAnswerKey)
          .single
          .line,
      5,
    );

    const badGrammarMd = '''# Bab 2

Pola: -은/는
- 저는 학생입니다.''';
    final grammarRes = BookImportValidator.validateBytes(
      filename: 'grammar.md',
      bytes: Uint8List.fromList(utf8.encode(badGrammarMd)),
    );
    expect(grammarRes.isValid, isFalse);
    expect(grammarRes.issues.single.line, 3);
    expect(
      grammarRes.issues.single.code,
      BookImportIssueCode.missingExplanation,
    );

    const imageMd = '''# Bab 1
| 한국어 | Arti |
| 안녕 | halo |

![foto](gambar.png)''';
    final imgRes = BookImportValidator.validateBytes(
      filename: 'img.md',
      bytes: Uint8List.fromList(utf8.encode(imageMd)),
    );
    expect(imgRes.isValid, isFalse);
    expect(imgRes.issues.single.line, 5);
    expect(imgRes.issues.single.code, BookImportIssueCode.imageResidue);

    const badCsv = 'korean,meaning\n안녕,halo\n감사,';
    final csvRes = BookImportValidator.validateBytes(
      filename: 'words.csv',
      bytes: Uint8List.fromList(utf8.encode(badCsv)),
    );
    expect(csvRes.isValid, isFalse);
    expect(csvRes.issues.single.line, 3);
    expect(csvRes.issues.single.code, BookImportIssueCode.missingMeaning);

    expect(
      IeumL10n.of(PreferredLanguage.id)
          .formatBookImportIssue(csvRes.issues.single),
      startsWith('Baris 3: '),
    );
    expect(
      IeumL10n.of(PreferredLanguage.en)
          .formatBookImportIssue(csvRes.issues.single),
      startsWith('Line 3: '),
    );
    expect(
      IeumL10n.of(PreferredLanguage.ko)
          .formatBookImportIssue(csvRes.issues.single),
      startsWith('3행: '),
    );
  });

  testWidgets(
      'ContentImportUploadSheet shows line-numbered error on bad markdown and uploads valid template',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final stubClient = _StubImportClient();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_SignedInAuthController.new),
          contentImportClientProvider.overrideWithValue(stubClient),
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

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Catatan Uji');
    await tester.enterText(
      fields.at(2),
      '# Bab 1\n| 한국어 | Arti |\n|---|---|\n| hello | halo |',
    );
    await tester.pump();

    final submitBtn = find.text('Unggah & Proses');
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).last,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    await tester.tap(submitBtn);
    await tester.pump();

    expect(find.textContaining('Baris 4:'), findsOneWidget);
    expect(stubClient.uploadCalls, 0);

    final templateText =
        File('assets/templates/ieum_book_template.md').readAsStringSync();
    await tester.enterText(fields.at(2), templateText);
    await tester.pump();
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(stubClient.uploadCalls, 1);
    expect(tester.takeException(), isNull);
  });
}
