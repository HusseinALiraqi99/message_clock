import 'package:flutter/material.dart';
import 'package:message_clock/model/reminder_model.dart';

class AddReminderPage extends StatefulWidget {
  const AddReminderPage({super.key});

  @override
  State<AddReminderPage> createState() => _AddReminderPageState();
}

class _AddReminderPageState extends State<AddReminderPage> {
  final TextEditingController _controller = TextEditingController();
  TimeOfDay? _selectedTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إضافة تذكير")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // العنوان
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "عنوان التذكير",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // اختيار الساعة
            Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedTime == null
                        ? "لم يتم اختيار ساعة"
                        : "الساعة: ${_selectedTime!.format(context)}",
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedTime = picked;
                      });
                    }
                  },
                  child: const Text("اختر ساعة"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // زر إضافة
            ElevatedButton(
              onPressed: () {
                if (_controller.text.isNotEmpty && _selectedTime != null) {
                  final now = DateTime.now();
                  final reminderTime = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    _selectedTime!.hour,
                    _selectedTime!.minute,
                  );

                  Navigator.pop(
                    context,
                    Reminder(title: _controller.text, time: reminderTime),
                  );
                }
              },
              child: const Text("إضافة"),
            ),
          ],
        ),
      ),
    );
  }
}
