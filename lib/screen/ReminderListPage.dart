import 'package:flutter/material.dart';
import 'package:message_clock/model/reminder_model.dart';
import 'package:message_clock/screen/AddReminderPage%20.dart';
import 'dart:async';


class ReminderListPage extends StatefulWidget {
  const ReminderListPage({super.key});

  @override
  State<ReminderListPage> createState() => _ReminderListPageState();
}

class _ReminderListPageState extends State<ReminderListPage> {
  final List<Reminder> _reminders = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // تحديث الوقت المتبقي كل ثانية
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {}); // يعيد بناء القائمة لتحديث الوقت المتبقي
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // دالة لحساب الوقت المتبقي
  String remainingTime(DateTime targetTime) {
    final now = DateTime.now();
    final diff = targetTime.difference(now);

    if (diff.isNegative) return "انتهى";
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;

    return "${hours}س ${minutes}د ${seconds}ث";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("قائمة التذكيرات")),
      body: _reminders.isEmpty
          ? const Center(child: Text("لا توجد تذكيرات حالياً"))
          : ListView.builder(
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final reminder = _reminders[index];
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(reminder.title),
                  subtitle: Text(
                    "الوقت المتبقي: ${remainingTime(reminder.time)}",
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddReminderPage()),
          );

          if (result != null && result is Reminder) {
            setState(() {
              _reminders.add(result);
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
