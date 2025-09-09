import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/app_database.dart';
import 'task_edit_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppDatabase db = Provider.of<AppDatabase>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Lista zadań')),
      body: StreamBuilder<List<Task>>(
        stream: db.watchAllTasksOrderedByDeadline(),
        builder: (context, snapshot) {
          final List<Task> tasks = snapshot.data ?? <Task>[];
          final completed = tasks.where((t) => t.isDone).toList();
          final active = tasks.where((t) => !t.isDone).toList();
          return Column(
            children: [
              // opcjonalny widget pogody — tutaj miejsce (wykonasz opcjonalnie)
              Expanded(
                child: ListView(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Aktywne', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    ...active.map((task) => TaskTile(task: task)).toList(),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Wykonane', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    ...completed.map((t) => TaskTile(task: t)).toList(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TaskEditScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TaskTile extends StatelessWidget {
  final Task task;
  const TaskTile({required this.task, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppDatabase db = Provider.of<AppDatabase>(context, listen: false);
    return Dismissible(
      key: ValueKey(task.id),
      background: Container(color: Colors.red, child: const Icon(Icons.delete, color: Colors.white)),
      onDismissed: (direction) async {
        await db.deleteTaskById(task.id);
      },
      child: CheckboxListTile(
        value: task.isDone,
        title: Text(task.title),
        subtitle: Text('Do: ${task.deadline.toLocal()}'),
        onChanged: (bool? value) async {
          if (value == true) {
            await db.markDone(task.id, DateTime.now());
            // opcjonalnie: cancel powiadomienia jeśli już jest
            // NotificationService().cancel(task.id);
          } else {
            await db.markUndone(task.id);
          }
        },
        secondary: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TaskEditScreen(existing: task))),
        ),
      ),
    );
  }
}
