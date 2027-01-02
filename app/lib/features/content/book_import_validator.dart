import 'dart:convert';
import 'dart:typed_data';

enum BookImportFormat {
  markdown,
  csv,
  tsv,
  pdf,
}

enum BookImportIssueCode {
  emptyFile,
  fileTooLarge,
  unsupportedFormat,
  invalidUtf8,
  imageResidue,
  missingHangul,
  missingMeaning,
  incompleteChoices,
  duplicateOrEmptyChoices,
  missingAnswerKey,
  missingExplanation,
  noExtractableItems,
}

class BookImportIssue {
  const BookImportIssue({
    required this.line,
    required this.code,
    this.detail = '',
  });

  final int line;
  final BookImportIssueCode code;
  final String detail;
}

class BookImportValidationResult {
  const BookImportValidationResult({
    required this.format,
    required this.issues,
    required this.countsByType,
  });

  final BookImportFormat? format;
  final List<BookImportIssue> issues;
  final Map<String, int> countsByType;

  bool get isValid => issues.isEmpty;

  int get totalItems =>
      countsByType.values.fold<int>(0, (sum, count) => sum + count);
}

class _NumberedLine {
  const _NumberedLine(this.lineNumber, this.text);

  final int lineNumber;
  final String text;
}

class BookImportValidator {
  BookImportValidator._();

  static const int maxFileBytes = 50 * 1024 * 1024;
  static const int minReadingBodyRunes = 40;
  static const int requiredChoiceCount = 4;

  static final RegExp _chapterHeadingPattern = RegExp(
    r'^(#{1,3}\s+.+|제\s*\d+\s*과.*|(?:Unit|Lesson|Chapter|Bab)\s+\d+.*)$',
  );
  static final RegExp _mcqChoicePattern = RegExp(
    r'^([①②③④]|[1-4][).]|[A-Da-d][).])\s*(.*)$',
  );
  static final RegExp _mcqAnswerPattern = RegExp(
    r'^(?:정답|답|answer|kunci)\s*[:：]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _grammarMarkerPattern = RegExp(
    r'^(?:문법|grammar|pola)\s*[:：]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _hangulPattern = RegExp(r'[\uAC00-\uD7A3\u3131-\u318E]');

  static bool containsHangul(String text) => _hangulPattern.hasMatch(text);

  static bool containsImageResidue(String text) {
    final lower = text.toLowerCase();
    return lower.contains('data:image') ||
        lower.contains('<img') ||
        lower.contains('<image') ||
        lower.contains('![');
  }

  static BookImportValidationResult validateBytes({
    required String filename,
    required Uint8List bytes,
  }) {
    if (bytes.isEmpty) {
      return const BookImportValidationResult(
        format: null,
        issues: [
          BookImportIssue(line: 1, code: BookImportIssueCode.emptyFile),
        ],
        countsByType: {},
      );
    }
    if (bytes.length > maxFileBytes) {
      return const BookImportValidationResult(
        format: null,
        issues: [
          BookImportIssue(line: 1, code: BookImportIssueCode.fileTooLarge),
        ],
        countsByType: {},
      );
    }
    if (_hasPdfMagic(bytes)) {
      return const BookImportValidationResult(
        format: BookImportFormat.pdf,
        issues: [],
        countsByType: {},
      );
    }
    if (_hasBinaryMagic(bytes) || bytes.contains(0)) {
      return const BookImportValidationResult(
        format: null,
        issues: [
          BookImportIssue(
            line: 1,
            code: BookImportIssueCode.unsupportedFormat,
          ),
        ],
        countsByType: {},
      );
    }

    final ext = _extensionOf(filename);
    if (ext == '.pdf') {
      return const BookImportValidationResult(
        format: null,
        issues: [
          BookImportIssue(
            line: 1,
            code: BookImportIssueCode.unsupportedFormat,
          ),
        ],
        countsByType: {},
      );
    }

    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return const BookImportValidationResult(
        format: null,
        issues: [
          BookImportIssue(line: 1, code: BookImportIssueCode.invalidUtf8),
        ],
        countsByType: {},
      );
    }

    if (ext == '.csv' || ext == '.tsv') {
      return _validateDelimited(
        text: text,
        format: ext == '.tsv' ? BookImportFormat.tsv : BookImportFormat.csv,
        delimiter: ext == '.tsv' ? '\t' : ',',
      );
    }
    if (ext == '.md' || ext == '.markdown' || ext == '.txt' || ext.isEmpty) {
      return _validateMarkdown(text);
    }
    return const BookImportValidationResult(
      format: null,
      issues: [
        BookImportIssue(line: 1, code: BookImportIssueCode.unsupportedFormat),
      ],
      countsByType: {},
    );
  }

  static BookImportValidationResult _validateDelimited({
    required String text,
    required BookImportFormat format,
    required String delimiter,
  }) {
    final issues = <BookImportIssue>[];
    final counts = <String, int>{'kartu_kosakata': 0};
    final rawLines = text.replaceAll('\r\n', '\n').split('\n');
    var seenFirstRow = false;

    for (var i = 0; i < rawLines.length; i++) {
      final lineNumber = i + 1;
      final line = rawLines[i].trim();
      if (line.isEmpty) {
        continue;
      }
      if (containsImageResidue(line)) {
        issues.add(
          BookImportIssue(
            line: lineNumber,
            code: BookImportIssueCode.imageResidue,
          ),
        );
        continue;
      }
      final cells = _splitDelimitedRow(line, delimiter);
      if (cells.length < 2) {
        issues.add(
          BookImportIssue(
            line: lineNumber,
            code: BookImportIssueCode.missingMeaning,
          ),
        );
        seenFirstRow = true;
        continue;
      }
      final korean = cells[0].trim();
      final meaning = cells[1].trim();
      if (!seenFirstRow && _isHeaderCell(korean)) {
        seenFirstRow = true;
        continue;
      }
      seenFirstRow = true;
      if (!containsHangul(korean)) {
        issues.add(
          BookImportIssue(
            line: lineNumber,
            code: BookImportIssueCode.missingHangul,
          ),
        );
        continue;
      }
      if (meaning.isEmpty) {
        issues.add(
          BookImportIssue(
            line: lineNumber,
            code: BookImportIssueCode.missingMeaning,
          ),
        );
        continue;
      }
      counts['kartu_kosakata'] = (counts['kartu_kosakata'] ?? 0) + 1;
    }

    if (issues.isEmpty && (counts['kartu_kosakata'] ?? 0) == 0) {
      issues.add(
        const BookImportIssue(
          line: 1,
          code: BookImportIssueCode.noExtractableItems,
        ),
      );
    }

    return BookImportValidationResult(
      format: format,
      issues: issues,
      countsByType: counts,
    );
  }

  static BookImportValidationResult _validateMarkdown(String text) {
    final issues = <BookImportIssue>[];
    final counts = <String, int>{
      'kartu_kosakata': 0,
      'soal_tata_bahasa': 0,
      'soal_pilihan': 0,
      'teks_bacaan': 0,
    };
    final rawLines = text.replaceAll('\r\n', '\n').split('\n');

    for (var i = 0; i < rawLines.length; i++) {
      if (containsImageResidue(rawLines[i])) {
        issues.add(
          BookImportIssue(
            line: i + 1,
            code: BookImportIssueCode.imageResidue,
          ),
        );
      }
    }

    final blocks = _collectBlocks(rawLines);
    for (final block in blocks) {
      _validateBlock(block, issues, counts);
    }

    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    if (issues.isEmpty && total == 0) {
      issues.add(
        const BookImportIssue(
          line: 1,
          code: BookImportIssueCode.noExtractableItems,
        ),
      );
    }

    return BookImportValidationResult(
      format: BookImportFormat.markdown,
      issues: issues,
      countsByType: counts,
    );
  }

  static List<List<_NumberedLine>> _collectBlocks(List<String> rawLines) {
    final blocks = <List<_NumberedLine>>[];
    var current = <_NumberedLine>[];

    void flush() {
      if (current.isNotEmpty) {
        blocks.add(current);
        current = <_NumberedLine>[];
      }
    }

    for (var i = 0; i < rawLines.length; i++) {
      final trimmed = rawLines[i].trim();
      if (trimmed.isEmpty) {
        flush();
        continue;
      }
      if (_chapterHeadingPattern.hasMatch(trimmed)) {
        flush();
        continue;
      }
      current.add(_NumberedLine(i + 1, trimmed));
    }
    flush();
    return blocks;
  }

  static void _validateBlock(
    List<_NumberedLine> lines,
    List<BookImportIssue> issues,
    Map<String, int> counts,
  ) {
    if (lines.isEmpty) {
      return;
    }
    final hasChoiceLine = lines.any((l) => _mcqChoicePattern.hasMatch(l.text));
    final hasAnswerLine = lines.any((l) => _mcqAnswerPattern.hasMatch(l.text));
    if (hasChoiceLine || hasAnswerLine) {
      _validateMcqBlock(lines, issues, counts);
      return;
    }

    final first = lines.first;
    if (_isGrammarHeader(first.text)) {
      _validateGrammarBlock(lines, issues, counts);
      return;
    }

    if (_looksLikeVocabBlock(lines)) {
      _validateVocabLines(lines, issues, counts);
      return;
    }

    final body = lines.map((l) => l.text).join('\n');
    if (containsHangul(body) && body.runes.length >= minReadingBodyRunes) {
      counts['teks_bacaan'] = (counts['teks_bacaan'] ?? 0) + 1;
    }
  }

  static void _validateMcqBlock(
    List<_NumberedLine> lines,
    List<BookImportIssue> issues,
    Map<String, int> counts,
  ) {
    final startLine = lines.first.lineNumber;
    final promptLines = <_NumberedLine>[];
    final choices = <String>[];
    var answerIndex = -1;

    for (final entry in lines) {
      final answerMatch = _mcqAnswerPattern.firstMatch(entry.text);
      if (answerMatch != null) {
        answerIndex = _parseAnswerToken(answerMatch.group(1) ?? '');
        continue;
      }
      final choiceMatch = _mcqChoicePattern.firstMatch(entry.text);
      if (choiceMatch != null) {
        choices.add((choiceMatch.group(2) ?? '').trim());
        continue;
      }
      if (choices.isEmpty) {
        promptLines.add(entry);
      }
    }

    var valid = true;
    final prompt = promptLines.map((l) => l.text).join(' ').trim();
    if (prompt.isEmpty || !containsHangul(prompt)) {
      issues.add(
        BookImportIssue(
          line:
              promptLines.isNotEmpty ? promptLines.first.lineNumber : startLine,
          code: BookImportIssueCode.missingHangul,
        ),
      );
      valid = false;
    }
    if (choices.length != requiredChoiceCount) {
      issues.add(
        BookImportIssue(
          line: startLine,
          code: BookImportIssueCode.incompleteChoices,
        ),
      );
      valid = false;
    } else if (!_choicesUniqueAndNonEmpty(choices)) {
      issues.add(
        BookImportIssue(
          line: startLine,
          code: BookImportIssueCode.duplicateOrEmptyChoices,
        ),
      );
      valid = false;
    }
    if (answerIndex < 0 || answerIndex >= requiredChoiceCount) {
      issues.add(
        BookImportIssue(
          line: startLine,
          code: BookImportIssueCode.missingAnswerKey,
        ),
      );
      valid = false;
    }
    if (valid) {
      counts['soal_pilihan'] = (counts['soal_pilihan'] ?? 0) + 1;
    }
  }

  static void _validateGrammarBlock(
    List<_NumberedLine> lines,
    List<BookImportIssue> issues,
    Map<String, int> counts,
  ) {
    final first = lines.first;
    final match = _grammarMarkerPattern.firstMatch(first.text);
    final pattern = match != null
        ? (match.group(1) ?? '').trim()
        : first.text.replaceFirst(RegExp(r'^[#*\-\s]+'), '').trim();
    final explanationLines = <String>[];
    for (final line in lines.skip(1)) {
      if (line.text.startsWith('- ') ||
          line.text.startsWith('* ') ||
          line.text.startsWith('•')) {
        continue;
      }
      explanationLines.add(line.text);
    }

    var valid = true;
    if (!containsHangul(pattern)) {
      issues.add(
        BookImportIssue(
          line: first.lineNumber,
          code: BookImportIssueCode.missingHangul,
        ),
      );
      valid = false;
    }
    if (explanationLines.join(' ').trim().isEmpty) {
      issues.add(
        BookImportIssue(
          line: first.lineNumber,
          code: BookImportIssueCode.missingExplanation,
        ),
      );
      valid = false;
    }
    if (valid) {
      counts['soal_tata_bahasa'] = (counts['soal_tata_bahasa'] ?? 0) + 1;
    }
  }

  static void _validateVocabLines(
    List<_NumberedLine> lines,
    List<BookImportIssue> issues,
    Map<String, int> counts,
  ) {
    for (final entry in lines) {
      final line = entry.text;
      if (line.startsWith('|')) {
        final trimmed = line.replaceAll(RegExp(r'^\|+|\|+$'), '');
        final parts = trimmed.split('|');
        if (parts.length < 2) {
          continue;
        }
        final left = parts[0].trim();
        final right = parts[1].trim();
        if (left.contains('---') || _isHeaderCell(left)) {
          continue;
        }
        if (!containsHangul(left)) {
          issues.add(
            BookImportIssue(
              line: entry.lineNumber,
              code: BookImportIssueCode.missingHangul,
            ),
          );
          continue;
        }
        if (right.isEmpty) {
          issues.add(
            BookImportIssue(
              line: entry.lineNumber,
              code: BookImportIssueCode.missingMeaning,
            ),
          );
          continue;
        }
        counts['kartu_kosakata'] = (counts['kartu_kosakata'] ?? 0) + 1;
        continue;
      }

      final cleaned = line.replaceFirst(RegExp(r'^[-*•\s]+'), '').trim();
      for (final sep in const [' - ', ' — ', ' : ', ': ', '\t']) {
        final idx = cleaned.indexOf(sep);
        if (idx < 0) {
          continue;
        }
        final left = cleaned.substring(0, idx).trim();
        final right = cleaned.substring(idx + sep.length).trim();
        if (!containsHangul(left)) {
          issues.add(
            BookImportIssue(
              line: entry.lineNumber,
              code: BookImportIssueCode.missingHangul,
            ),
          );
          break;
        }
        if (right.isEmpty) {
          issues.add(
            BookImportIssue(
              line: entry.lineNumber,
              code: BookImportIssueCode.missingMeaning,
            ),
          );
          break;
        }
        counts['kartu_kosakata'] = (counts['kartu_kosakata'] ?? 0) + 1;
        break;
      }
    }
  }

  static bool _isGrammarHeader(String line) {
    if (_grammarMarkerPattern.hasMatch(line)) {
      return true;
    }
    return (line.contains('-아/어') || line.contains('-(으)')) &&
        containsHangul(line);
  }

  static bool _looksLikeVocabBlock(List<_NumberedLine> lines) {
    for (final entry in lines) {
      if (entry.text.startsWith('|')) {
        return true;
      }
      final cleaned = entry.text.replaceFirst(RegExp(r'^[-*•\s]+'), '').trim();
      for (final sep in const [' - ', ' — ', ' : ', ': ', '\t']) {
        if (cleaned.contains(sep)) {
          return true;
        }
      }
    }
    return false;
  }

  static bool _isHeaderCell(String value) {
    final lower = value.toLowerCase().trim();
    return lower == 'korean' ||
        lower == 'hangul' ||
        lower == 'word' ||
        lower == '단어' ||
        lower == '한국어';
  }

  static int _parseAnswerToken(String raw) {
    final token = raw.trim().toUpperCase();
    if (token.startsWith('①') ||
        token.startsWith('1') ||
        token.startsWith('A')) {
      return 0;
    }
    if (token.startsWith('②') ||
        token.startsWith('2') ||
        token.startsWith('B')) {
      return 1;
    }
    if (token.startsWith('③') ||
        token.startsWith('3') ||
        token.startsWith('C')) {
      return 2;
    }
    if (token.startsWith('④') ||
        token.startsWith('4') ||
        token.startsWith('D')) {
      return 3;
    }
    return -1;
  }

  static bool _choicesUniqueAndNonEmpty(List<String> choices) {
    final seen = <String>{};
    for (final choice in choices) {
      if (choice.isEmpty || seen.contains(choice)) {
        return false;
      }
      seen.add(choice);
    }
    return true;
  }

  static List<String> _splitDelimitedRow(String line, String delimiter) {
    if (delimiter == '\t') {
      return line.split('\t');
    }
    final result = <String>[];
    final buf = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
        continue;
      }
      if (ch == delimiter && !inQuotes) {
        result.add(buf.toString());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString());
    return result;
  }

  static bool _hasPdfMagic(Uint8List bytes) {
    return bytes.length >= 5 &&
        bytes[0] == 0x25 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x44 &&
        bytes[3] == 0x46 &&
        bytes[4] == 0x2D;
  }

  static bool _hasBinaryMagic(Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return true;
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return true;
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        bytes[2] == 0x03 &&
        bytes[3] == 0x04) {
      return true;
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x7F &&
        bytes[1] == 0x45 &&
        bytes[2] == 0x4C &&
        bytes[3] == 0x46) {
      return true;
    }
    if (bytes.length >= 2 && bytes[0] == 0x4D && bytes[1] == 0x5A) {
      return true;
    }
    return false;
  }

  static String _extensionOf(String filename) {
    final trimmed = filename.trim().toLowerCase();
    final dot = trimmed.lastIndexOf('.');
    if (dot < 0) {
      return '';
    }
    return trimmed.substring(dot);
  }
}
