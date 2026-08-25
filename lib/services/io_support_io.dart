import 'dart:io';

import 'package:flutter/widgets.dart';

bool get isDesktopSqlite => Platform.isWindows || Platform.isLinux;

bool get isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');

bool localFileExists(String path) => File(path).existsSync();

ImageProvider localFileImage(String path) => FileImage(File(path));

Future<void> ensureDirectory(String path) async {
  final dir = Directory(path);
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
}

Future<void> copyLocalFile(String from, String to) async {
  await File(from).copy(to);
}

Future<void> writeLocalBytes(String path, List<int> bytes) async {
  await File(path).writeAsBytes(bytes);
}
