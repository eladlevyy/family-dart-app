import 'package:flutter_test/flutter_test.dart';
import 'package:kids_chores/models/chore.dart';

void main() {
  Chore chore({
    required ChoreFrequency frequency,
    required DateTime dueDate,
    ChoreStatus status = ChoreStatus.completed,
  }) {
    return Chore(
      title: 'Make bed',
      description: '',
      assignedTo: 'child',
      points: 5,
      frequency: frequency,
      dueDate: dueDate,
      status: status,
      completedAt: dueDate,
      completedBy: 'child',
    );
  }

  test('daily completed chore comes back the next day', () {
    final yesterday = DateTime(2026, 8, 23, 18);
    final today = DateTime(2026, 8, 24, 9);
    final rolled = chore(frequency: ChoreFrequency.daily, dueDate: yesterday)
        .rolledIntoCurrentPeriod(today);

    expect(rolled.status, ChoreStatus.pending);
    expect(rolled.completedAt, isNull);
    expect(rolled.dueDate!.year, 2026);
    expect(rolled.dueDate!.month, 8);
    expect(rolled.dueDate!.day, 24);
  });

  test('weekly chore comes back after its due day', () {
    final due = DateTime(2026, 8, 24, 18);
    final item = chore(frequency: ChoreFrequency.weekly, dueDate: due);

    expect(
      item.rolledIntoCurrentPeriod(DateTime(2026, 8, 24, 20)).status,
      ChoreStatus.completed,
    );

    final rolled = item.rolledIntoCurrentPeriod(DateTime(2026, 8, 25, 9));
    expect(rolled.status, ChoreStatus.pending);
    expect(rolled.dueDate!.day, 31);
  });

  test('one-time chores are not rolled', () {
    final item = chore(
      frequency: ChoreFrequency.oneTime,
      dueDate: DateTime(2026, 8, 1),
    );
    final rolled = item.rolledIntoCurrentPeriod(DateTime(2026, 8, 24));
    expect(rolled.status, ChoreStatus.completed);
    expect(rolled.dueDate, item.dueDate);
  });
}
