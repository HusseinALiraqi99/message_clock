import 'package:flutter/material.dart';
import 'package:message_clock/database/Database Helper.dart';
import 'dart:async';

class ReminderListPage extends StatefulWidget {
  const ReminderListPage({super.key});

  @override
  _ReminderListPageState createState() => _ReminderListPageState();
}

class _ReminderListPageState extends State<ReminderListPage> {
  List<Map<String, dynamic>> reminders = [];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadReminders();
    // تحديث الوقت المتبقي كل ثانية
    timer = Timer.periodic(const Duration(seconds: 1), (_) => loadReminders());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void loadReminders() async {
    final data = await DBHelper.getAll();
    setState(() => reminders = data);
  }

  String remainingTime(String isoTime) {
    final dateTime = DateTime.parse(isoTime);
    final now = DateTime.now();
    final diff = dateTime.difference(now);

    if (diff.isNegative) return "انتهى";
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    return "${hours}س ${minutes}د ${seconds}ث";
  }

  // حذف التذكير
  void deleteReminder(int id) async {
    final db = await DBHelper.initDB();
    await db.delete("reminders", where: "id = ?", whereArgs: [id]);
    loadReminders();
  }

  // تعديل التذكير
  void editReminder(Map<String, dynamic> reminder) async {
    final TextEditingController msgController =
        TextEditingController(text: reminder['message']);
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(DateTime.parse(reminder['time']));

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تعديل التذكير"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: msgController, decoration: const InputDecoration(labelText: "الرسالة")),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );
                if (time != null) selectedTime = time;
              },
              child: Text("${selectedTime.hour}:${selectedTime.minute}"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () async {
              final now = DateTime.now();
              DateTime reminderTime = DateTime(
                now.year,
                now.month,
                now.day,
                selectedTime.hour,
                selectedTime.minute,
              );
              if (reminderTime.isBefore(now)) reminderTime = reminderTime.add(const Duration(days: 1));

              final db = await DBHelper.initDB();
              await db.update(
                "reminders",
                {"message": msgController.text, "time": reminderTime.toIso8601String()},
                where: "id = ?",
                whereArgs: [reminder['id']],
              );
              Navigator.pop(context);
              loadReminders();
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("قائمة التذكيرات")),
      body: ListView.builder(
        itemCount: reminders.length,
        itemBuilder: (context, index) {
          final item = reminders[index];
          return ListTile(
            title: Text(item['message']),
            subtitle: Text("الوقت المتبقي: ${remainingTime(item['time'])}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => editReminder(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteReminder(item['id']),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
