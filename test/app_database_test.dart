import 'package:flutter_test/flutter_test.dart';
import 'package:kids_chores/models/child.dart';
import 'package:kids_chores/models/chore.dart';
import 'package:kids_chores/services/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('saves and loads children and chores', () async {
    final db = AppDatabase.instance;
    await db.close();
    await db.init(path: inMemoryDatabasePath);

    final child = Child(id: 'kid-1', name: 'Sam', avatarUrl: '🦊');
    await db.saveChildren([child]);
    await db.saveChores([
      Chore(
        id: 'chore-1',
        title: 'Make bed',
        description: '',
        assignedTo: child.id,
        points: 5,
        frequency: ChoreFrequency.daily,
      ),
    ]);

    final children = await db.getChildren();
    final chores = await db.getChores();
    expect(children.single.name, 'Sam');
    expect(chores.single.title, 'Make bed');
    expect(chores.single.assignedTo, 'kid-1');

    await db.close();
  });
}
