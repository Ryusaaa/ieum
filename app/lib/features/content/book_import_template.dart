import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

const String bookImportTemplateFilename = 'ieum_book_template.md';
const String bookImportTemplateAssetPath =
    'assets/templates/ieum_book_template.md';

const String defaultBookImportTemplate = '''# Bab 1: Kosakata Sehari-hari

| 한국어 | Arti | Jenis Kata |
|---|---|---|
| 안녕하세요 | Halo / Apa kabar | ungkapan |
| 감사합니다 | Terima kasih | ungkapan |
| 도서관 | Perpustakaan | nomina |
| 공부하다 | Belajar | verba |

# Bab 2: Tata Bahasa Dasar

Pola: -은/는 (Partikel Topik)
Penanda topik atau subjek yang dibicarakan; -은 dipakai setelah konsonan akhir (받침), sedangkan -는 setelah vokal.
- 저는 한국어를 공부합니다. (Saya belajar bahasa Korea.)
- 오늘은 날씨가 정말 좋습니다. (Hari ini cuacanya sangat bagus.)

# Bab 3: Latihan Pilihan Ganda

도서관에서 조용히 책을 (   ).
1) 읽습니다
2) 먹습니다
3) 입습니다
4) 탑니다
Kunci: 1

# Bab 4: Teks Bacaan

오늘 아침에 도서관에 가서 한국어 단어를 열심히 외웠습니다. 처음에는 조금 어려웠지만 매일 연습하니까 점점 재미있어졌습니다.
''';

const String defaultBookImportConversionPrompt =
    '''Ubah materi bahasa Korea berikut menjadi dokumen Markdown (.md) sesuai format impor aplikasi Ieum:
1. Pisahkan bab dengan heading `# Bab N: Judul Bab`.
2. Untuk kosakata, gunakan tabel Markdown 3 kolom:
   | 한국어 | Arti | Jenis Kata |
   |---|---|---|
3. Untuk tata bahasa, buat blok terpisah dengan baris kosong:
   Pola: <pola Hangul>
   <1-2 baris penjelasan ringkas>
   - <contoh kalimat Korea> (<terjemahan>)
4. Untuk soal pilihan ganda, buat blok terpisah dengan tepat 4 opsi:
   <kalimat soal mengandung Hangul>
   1) <opsi 1>
   2) <opsi 2>
   3) <opsi 3>
   4) <opsi 4>
   Kunci: <1-4>
5. Untuk teks bacaan, tulis paragraf Hangul minimal 40 karakter dalam satu blok.
6. Jangan sertakan gambar. Keluarkan hanya Markdown bersih siap simpan sebagai .md.''';

Future<String> loadBookImportTemplate() async {
  try {
    final loaded = await rootBundle.loadString(bookImportTemplateAssetPath);
    if (loaded.trim().isNotEmpty) {
      return loaded;
    }
  } on FlutterError {
    return defaultBookImportTemplate;
  } catch (_) {
    return defaultBookImportTemplate;
  }
  return defaultBookImportTemplate;
}

typedef BookImportTemplateSaver = Future<String> Function(
  String filename,
  String content,
);

Future<String> _saveTemplateToDocuments(
  String filename,
  String content,
) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(content, flush: true);
  return file.path;
}

final bookImportTemplateSaverProvider = Provider<BookImportTemplateSaver>(
  (_) => _saveTemplateToDocuments,
);
