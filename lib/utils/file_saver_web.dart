import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads a text file in the browser.
Future<void> saveTextFile(String fileName, String content, String mimeType) async {
  final blob = web.Blob([content.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..click();
  // Give the browser time to start the download before releasing the file.
  Future<void>.delayed(const Duration(seconds: 10), () => web.URL.revokeObjectURL(url));
}
