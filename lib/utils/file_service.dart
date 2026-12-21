import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../models/snippet.dart';

class FileService {
  static const String _separator = '=====SNIPPET=====';

  /// Importe des snippets depuis un fichier .txt
  static Future<List<Snippet>?> importFromTxt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    String content;
    if (result.files.single.bytes != null) {
      content = String.fromCharCodes(result.files.single.bytes!);
    } else if (result.files.single.path != null) {
      content = await File(result.files.single.path!).readAsString();
    } else {
      return null;
    }
    return parseSnippets(content);
  }

  static List<Snippet> parseSnippets(String content) {
    final snippets = <Snippet>[];
    final blocks = content.split(_separator);

    for (final block in blocks) {
      final trimmed = block.trim();
      if (trimmed.isEmpty) continue;

      final lines = trimmed.split('\n');
      String? title, language, category, description;
      final tags = <String>[];
      final codeLines = <String>[];
      bool inCode = false;

      for (final line in lines) {
        if (line.startsWith('TITLE:')) {
          title = line.substring(6).trim();
        } else if (line.startsWith('LANGUAGE:')) {
          language = line.substring(9).trim();
        } else if (line.startsWith('CATEGORY:')) {
          category = line.substring(9).trim();
        } else if (line.startsWith('TAGS:')) {
          final raw = line.substring(5).trim();
          if (raw.isNotEmpty) {
            tags.addAll(raw
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty));
          }
        } else if (line.startsWith('DESCRIPTION:')) {
          description = line.substring(12).trim();
        } else if (line.trim() == 'CODE_START') {
          inCode = true;
        } else if (line.trim() == 'CODE_END') {
          inCode = false;
        } else if (inCode) {
          codeLines.add(line);
        }
      }

      if (title != null &&
          language != null &&
          category != null &&
          codeLines.isNotEmpty) {
        snippets.add(Snippet(
          id: DateTime.now().millisecondsSinceEpoch.toString() +
              '_${snippets.length}',
          title: title,
          language: language,
          category: category,
          code: codeLines.join('\n'),
          description: description ?? '',
          tags: tags,
        ));
      }
    }

    return snippets;
  }
}