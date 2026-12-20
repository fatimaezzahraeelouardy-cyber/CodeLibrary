import 'package:material_ui/material_ui.dart';

class SyntaxHighlighter {
  static const Set<String> keywords = {
    'if',
    'else',
    'for',
    'while',
    'return',
    'class',
    'final',
    'var',
    'const',
    'void',
    'int',
    'double',
    'String',
    'bool',
    'true',
    'false',
    'null',
    'import',
    'export',
    'extends',
    'implements',
    'with',
    'new',
    'this',
    'super',
    'static',
    'async',
    'await',
    'try',
    'catch',
    'finally',
    'throw',
    'function',
    'def',
    'from',
    'in',
    'and',
    'or',
    'not',
    'let',
    'public',
    'private',
    'protected',
    'package',
    'use',
    'require',
  };

  static const Set<String> types = {
    'List',
    'Map',
    'Set',
    'Future',
    'Stream',
    'Widget',
    'BuildContext',
    'State',
    'StatelessWidget',
    'StatefulWidget',
    'Scaffold',
    'Container',
    'Text',
    'Row',
    'Column',
    'Center',
    'Expanded',
    'Padding',
  };

  static TextSpan build(String code, {String language = ''}) {
    final lang = language.trim().toLowerCase();
    final marker = switch (lang) {
      'python' || 'py' || 'bash' || 'shell' || 'ruby' => '#',
      'sql' || 'postgresql' || 'mysql' => '--',
      _ => '//',
    };
    final regex = RegExp(
      '($marker.*)'
      r'''|("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')|(\b\d+(?:\.\d+)?\b)|(\b[A-Za-z_]\w*\b)|([{}()\[\];,.])''',
    );
    final lines = code.split('\n');
    final spans = <InlineSpan>[];

    for (var i = 0; i < lines.length; i++) {
      spans.addAll(_highlightLine(lines[i], regex, sql: marker == '--'));
      if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }

    return TextSpan(
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        height: 1.6,
        color: Color(0xFFE0E0E0),
      ),
      children: spans,
    );
  }

  static List<InlineSpan> _highlightLine(
    String line,
    RegExp regex, {
    required bool sql,
  }) {
    final result = <InlineSpan>[];
    int last = 0;
    for (final m in regex.allMatches(line)) {
      if (m.start > last) {
        result.add(TextSpan(text: line.substring(last, m.start)));
      }

      final text = m.group(0)!;
      if (m.group(1) != null) {
        result.add(
          TextSpan(
            text: text,
            style: const TextStyle(
              color: Color(0xFF6A9955),
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      } else if (m.group(2) != null) {
        result.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Color(0xFFCE9178)),
          ),
        );
      } else if (m.group(3) != null) {
        result.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Color(0xFFB5CEA8)),
          ),
        );
      } else if (m.group(4) != null) {
        const sqlWords = {
          'select',
          'from',
          'where',
          'join',
          'on',
          'order',
          'group',
          'having',
          'by',
          'as',
          'and',
          'or',
          'insert',
          'into',
          'update',
          'delete',
          'values',
          'limit',
        };
        final color = sql && sqlWords.contains(text.toLowerCase())
            ? const Color(0xFF569CD6)
            : _wordColor(text);
        result.add(
          TextSpan(
            text: text,
            style: TextStyle(color: color),
          ),
        );
      } else {
        result.add(
          TextSpan(
            text: text,
            style: const TextStyle(color: Color(0xFFD4D4D4)),
          ),
        );
      }

      last = m.end;
    }
    if (last < line.length) {
      result.add(TextSpan(text: line.substring(last)));
    }
    return result;
  }

  static Color _wordColor(String word) {
    if (keywords.contains(word)) return const Color(0xFF569CD6);
    if (types.contains(word)) return const Color(0xFF4EC9B0);
    if (word.startsWith('_')) return const Color(0xFF9CDCFE);
    if (word[0] == word[0].toUpperCase()) return const Color(0xFF4EC9B0);
    return const Color(0xFFDCDCAA);
  }
}
