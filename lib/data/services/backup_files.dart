import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Saves and opens backup files through the system file dialogs.
abstract interface class BackupFiles {
  /// Returns false when the user cancels.
  Future<bool> save(String fileName, String contents);

  /// Returns null when the user cancels.
  Future<String?> open();
}

class SystemBackupFiles implements BackupFiles {
  const SystemBackupFiles();

  @override
  Future<bool> save(String fileName, String contents) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(contents)),
      mimeType: 'application/json',
      dialogTitle: 'Salvar backup',
    );
    return uri != null;
  }

  @override
  Future<String?> open() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Abrir backup',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return null;
    return utf8.decode(await files.first.readAsBytes());
  }
}
