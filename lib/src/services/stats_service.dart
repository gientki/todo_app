import '../data/app_database.dart';

Future<Map<int, int>> productiveDays(AppDatabase db) async {
  final doneTasks = await (db.select(db.tasks)..where((t) => t.isDone.equals(true))).get();

  final Map<int, int> counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0};

  for (final t in doneTasks) {
    final DateTime? c = t.completedAt;
    if (c != null) {
      counts[c.weekday] = (counts[c.weekday] ?? 0) + 1;
    }
  }

  return counts;
}
