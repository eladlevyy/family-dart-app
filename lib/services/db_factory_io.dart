import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'io_support.dart';

void setupDatabaseFactory() {
  if (isDesktopSqlite) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}
