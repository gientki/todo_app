import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/app_database.dart';
import '../services/notification_service.dart';
import 'package:drift/drift.dart' as drift; 


class TaskEditScreen extends StatefulWidget {
  final Task? existing; // jeśli edytujemy zadanie, przekazujemy je
  const TaskEditScreen({Key? key, this.existing}) : super(key: key);

  @override
  _TaskEditScreenState createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _descController = TextEditingController(text: widget.existing?.description ?? '');
    _deadline = widget.existing?.deadline ?? DateTime.now().add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? DateTime.now()),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _saveTask() async {
  if (!_formKey.currentState!.validate() || _deadline == null) return;

  final db = Provider.of<AppDatabase>(context, listen: false);
  final notifications = NotificationService();

  // drift.Value zamiast Value
  final drift.Value<String?> descValue = _descController.text.isEmpty
      ? const drift.Value.absent()
      : drift.Value(_descController.text);

  if (widget.existing == null) {
    // Tworzenie nowego zadania
    final id = await db.insertTask(TasksCompanion.insert(
      title: _titleController.text,
      description: descValue,
      deadline: _deadline!,
    ));

    // Ustawienie powiadomienia 1h przed deadline
    await notifications.scheduleReminder(
      id: id,
      title: _titleController.text,
      scheduledDate: _deadline!.subtract(const Duration(hours: 1)),
    );
  } else {
    // Edycja istniejącego zadania
    await db.updateTaskData(widget.existing!.id, TasksCompanion(
      title: drift.Value(_titleController.text),
      description: descValue,
      deadline: drift.Value(_deadline!),
    ));

    // Aktualizacja powiadomienia
    await notifications.cancel(widget.existing!.id);
    await notifications.scheduleReminder(
      id: widget.existing!.id,
      title: _titleController.text,
      scheduledDate: _deadline!.subtract(const Duration(hours: 1)),
    );
  }

  Navigator.of(context).pop(); // Powrót do listy zadań
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Nowe zadanie' : 'Edytuj zadanie'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Tytuł'),
                validator: (value) => value == null || value.isEmpty ? 'Wprowadź tytuł' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Opis (opcjonalny)'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _deadline != null
                          ? 'Deadline: ${_deadline!.toLocal()}'
                          : 'Wybierz deadline',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDeadline,
                    child: const Text('Wybierz datę'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTask,
                child: const Text('Zapisz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
