import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Opens the share sheet with a text file, so the user can save or send it.
Future<void> saveTextFile(String fileName, String content, String mimeType) async {
  final file = XFile.fromData(utf8.encode(content), mimeType: mimeType, name: fileName);
  await SharePlus.instance.share(ShareParams(files: [file], fileNameOverrides: [fileName]));
}
