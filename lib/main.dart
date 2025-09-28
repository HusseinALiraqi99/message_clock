import 'package:flutter/material.dart';
import 'package:message_clock/screen/AddReminderPage%20.dart';
import 'package:message_clock/screen/ReminderListPage.dart';
import 'package:message_clock/server/NotificationService%20.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق التذكير',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const AddReminderPage(),
        '/list': (context) => const ReminderListPage(),
      },
    );
  }
}
