import 'package:flutter/widgets.dart';

bool get isDesktopSqlite => false;

bool get isFlutterTest => false;

bool localFileExists(String path) => false;

ImageProvider localFileImage(String path) {
  throw UnsupportedError('Local files are not available on web.');
}

Future<void> ensureDirectory(String path) async {}

Future<void> copyLocalFile(String from, String to) async {}

Future<void> writeLocalBytes(String path, List<int> bytes) async {}
