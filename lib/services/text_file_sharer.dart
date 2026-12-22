import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a text file to the user: the system share sheet on a device, or a
/// share or download in the browser, where there is no file system.
Future<void> shareTextFile({
  required String content,
  required String filename,
  required String text,
  String mimeType = 'text/plain',
}) async {
  if (kIsWeb) {
    final file = XFile.fromData(
      utf8.encode(content),
      name: filename,
      mimeType: mimeType,
    );
    await Share.shareXFiles([file], text: text, fileNameOverrides: [filename]);
    return;
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsString(content);
  await Share.shareXFiles([XFile(file.path)], text: text);
}
