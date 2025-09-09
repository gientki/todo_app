import 'package:flutter/material.dart';
import 'src/data/app_database.dart';
import 'src/services/notification_service.dart';
import 'package:provider/provider.dart';
import 'src/ui/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final notifications = NotificationService();
  await notifications.init();

  runApp(MyApp(db: db, notifications: notifications));
}

class MyApp extends StatelessWidget {
  final AppDatabase db;
  final NotificationService notifications;
  const MyApp({required this.db, required this.notifications, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Provider<AppDatabase>.value(
      value: db,
      child: MaterialApp(
        title: 'Todo App',
        theme: ThemeData(useMaterial3: true),
        home: const HomeScreen(),
      ),
    );
  }
}
