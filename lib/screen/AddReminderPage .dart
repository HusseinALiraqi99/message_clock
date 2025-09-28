import 'package:flutter/material.dart';
import 'package:message_clock/database/Database%20Helper.dart';
import 'package:message_clock/server/NotificationService%20.dart';


class AddReminderPage extends StatefulWidget {
  const AddReminderPage({super.key});

  @override
  _AddReminderPageState createState() => _AddReminderPageState();
}

class _AddReminderPageState extends State<AddReminderPage> {
  final TextEditingController _msgController = TextEditingController();
  TimeOfDay? selectedTime;

  void saveReminder() async {
    if (_msgController.text.isEmpty || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("الرجاء إدخال الرسالة والوقت")),
      );
      return;
    }

    final now = DateTime.now();
    DateTime reminderTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    // إذا الوقت مر بالفعل اليوم → أضف يوم
    if (reminderTime.isBefore(now)) {
      reminderTime = reminderTime.add(const Duration(days: 1));
    }

    // حفظ في SQLite
    await DBHelper.insert({
      "message": _msgController.text,
      "time": reminderTime.toIso8601String(),
    });

    // جدولة الإشعار
    await NotificationService.scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: "تذكير",
      body: _msgController.text,
      dateTime: reminderTime,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("تم حفظ التذكير")),
    );

    _msgController.clear();
    setState(() => selectedTime = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إضافة تذكير")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _msgController,
              decoration: const InputDecoration(labelText: "الرسالة"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (time != null) setState(() => selectedTime = time);
              },
              child: Text(selectedTime == null
                  ? "اختر الوقت"
                  : "${selectedTime!.hour}:${selectedTime!.minute}"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveReminder,
              child: const Text("حفظ التذكير"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/list');
              },
              child: const Text("عرض التذكيرات"),
            ),
          ],
        ),
      ),
    );
  }
}
