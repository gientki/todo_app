// lib/src/data/app_database.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get deadline => dateTime()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'todo_app.sqlite'));
    // SqfliteQueryExecutor używa sqflite i zapisuje DB w file.path
    return SqfliteQueryExecutor(path: file.path, singleInstance: true);
  });
}

@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // CRUD + obserwowanie
  Stream<List<Task>> watchAllTasksOrderedByDeadline() {
    final q = (select(tasks)..orderBy([(t) => OrderingTerm(expression: t.deadline)]));
    return q.watch();
  }

  Future<int> insertTask(TasksCompanion entry) => into(tasks).insert(entry);

  Future<int> updateTaskData(int id, TasksCompanion entry) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<int> deleteTaskById(int id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  Future<void> markDone(int id, DateTime completedAt) {
    return (update(tasks)..where((t) => t.id.equals(id)))
        .write(TasksCompanion(isDone: Value(true), completedAt: Value(completedAt)));
  }

  Future<void> markUndone(int id) {
    return (update(tasks)..where((t) => t.id.equals(id)))
        .write(TasksCompanion(isDone: Value(false), completedAt: Value(null)));
  }

  Future<Task?> getTaskById(int id) async {
    return (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }
}
