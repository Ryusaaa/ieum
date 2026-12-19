import 'package:flutter/material.dart';

class IeumFormattedText extends StatelessWidget {
  const IeumFormattedText({
    super.key,
    required this.text,
    this.style,
  });

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle =
        (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
      height: 1.5,
    );
    final spans = _parseLines(text, effectiveStyle);
    return Text.rich(
      TextSpan(style: effectiveStyle, children: spans),
    );
  }

  List<InlineSpan> _parseLines(String raw, TextStyle? baseStyle) {
    final lines = raw.replaceAll('\r\n', '\n').split('\n');
    final spans = <InlineSpan>[];

    for (var i = 0; i < lines.length; i++) {
      if (i > 0) {
        spans.add(const TextSpan(text: '\n'));
      }
      var line = lines[i];
      var isHeading = false;
      final headingMatch = RegExp(r'^\s{0,3}#{1,6}\s+(.*)$').firstMatch(line);
      if (headingMatch != null) {
        line = headingMatch.group(1) ?? '';
        isHeading = true;
      } else if (RegExp(r'^\s*[-*]\s+').hasMatch(line)) {
        line = line.replaceFirst(RegExp(r'^\s*[-*]\s+'), '• ');
      }
      final lineStyle = isHeading
          ? baseStyle?.copyWith(fontWeight: FontWeight.w800)
          : baseStyle;
      spans.addAll(_parseInline(line, lineStyle));
    }
    return spans;
  }

  List<InlineSpan> _parseInline(String line, TextStyle? baseStyle) {
    final pattern = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`|\*([^*]+)\*');
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in pattern.allMatches(line)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: _stripDanglingMarkers(line.substring(cursor, match.start)),
            style: baseStyle,
          ),
        );
      }
      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: baseStyle?.copyWith(fontWeight: FontWeight.w800),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: baseStyle?.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (match.group(3) != null) {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: baseStyle?.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < line.length) {
      spans.add(
        TextSpan(
          text: _stripDanglingMarkers(line.substring(cursor)),
          style: baseStyle,
        ),
      );
    }
    return spans;
  }

  String _stripDanglingMarkers(String segment) {
    return segment.replaceAll('**', '').replaceAll('`', '');
  }
}
