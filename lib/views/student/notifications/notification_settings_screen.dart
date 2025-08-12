import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  NotificationSettingsScreenState createState() =>
      NotificationSettingsScreenState();
}

class NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool eventReminders = true;
  bool appUpdates = true;
  bool newFollowers = false;
  bool specialOffers = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notification Settings"),
        backgroundColor: AppColors.primary,
        titleTextStyle: const TextStyle(color: AppColors.white, fontSize: 22),
        leading: GestureDetector(
          onTap: () => Get.back(),
          child:
              const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white),
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage Notifications",
              style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSwitchTile("Event Reminders", eventReminders, (value) {
              setState(() => eventReminders = value);
            }),
            _buildSwitchTile("App Updates", appUpdates, (value) {
              setState(() => appUpdates = value);
            }),
            _buildSwitchTile("Special Offers", specialOffers, (value) {
              setState(() => specialOffers = value);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title,
          style: const TextStyle(color: AppColors.primary, fontSize: 16)),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.purpleAccent,
    );
  }
}
