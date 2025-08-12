import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/notification/notification_controller.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  SendNotificationScreenState createState() => SendNotificationScreenState();
}

class SendNotificationScreenState extends State<SendNotificationScreen> {
  final NotificationController notificationController = Get.find();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  String selectedAudience = "All Students";
  DateTime? scheduledDate;

  void _showPreviewDialog() {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields before previewing");
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titleController.text),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(messageController.text),
            const SizedBox(height: 10),
            Text("Audience: $selectedAudience"),
            if (scheduledDate != null)
              Text(
                  "Scheduled for: ${DateFormat('yyyy-MM-dd hh:mm a').format(scheduledDate!)}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Edit")),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _sendNotification();
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }

  void _sendNotification() {
    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return;
    }

    notificationController.sendNotification(
      titleController.text,
      messageController.text,
      selectedAudience,
      scheduledDate,
    );

    Get.snackbar("Success", "Notification sent!");
    Get.back();
  }

  void _pickDateTime() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null) {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (pickedTime != null) {
        setState(() {
          scheduledDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Send Notification",
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(onPressed: ()=> Get.back(), icon: Icon(CupertinoIcons.back, color: Colors.white,),),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: "Message"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedAudience,
              items: ["All Students", "Specific Department", "Event Attendees"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => selectedAudience = value!),
              decoration: const InputDecoration(labelText: "Audience"),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text(scheduledDate == null
                  ? "Pick a scheduled time"
                  : "Scheduled: ${DateFormat('yyyy-MM-dd hh:mm a').format(scheduledDate!)}"),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDateTime,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _showPreviewDialog,
                  child: const Text("Preview"),
                ),
                ElevatedButton(
                  onPressed: _sendNotification,
                  child: const Text("Send Now"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
