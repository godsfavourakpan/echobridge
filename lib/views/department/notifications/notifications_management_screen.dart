import 'package:echobridge/core/theme/app_colors.dart';
import 'package:echobridge/views/department/navigation_drawer.dart';
import 'package:echobridge/views/department/notification_form_screen/notification_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/notification/notification_controller.dart';

class NotificationsManagementScreen extends StatelessWidget {
  final NotificationController notificationController =
  Get.put(NotificationController());

  NotificationsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      drawer: CustomNavigationDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.shade500,
                hintText: "Search notifications...",
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (query) => notificationController.searchQuery.value = query,
            ),
            const SizedBox(height: 16),

            // Notifications List
            Expanded(
              child: Obx(() {
                if (notificationController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                var filteredNotifications = notificationController.notifications.where((notification) {
                  final query = notificationController.searchQuery.value.toLowerCase();
                  return notification.title.toLowerCase().contains(query) ||
                      notification.message.toLowerCase().contains(query);
                }).toList();

                if (filteredNotifications.isEmpty) {
                  return const Center(
                    child: Text("No notifications found", style: TextStyle(color: Colors.black54)),
                  );
                }

                return ListView.builder(
                  itemCount: filteredNotifications.length,
                  itemBuilder: (context, index) {
                    final notification = filteredNotifications[index];

                    return Dismissible(
                      key: Key(notification.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        notificationController.deleteNotification(notification.id);
                      },
                      child: Card(
                        color: AppColors.eventCardBackground,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const Icon(Icons.notifications, color: Colors.white),
                          title: Text(notification.title, style: const TextStyle(color: Colors.white)),
                          subtitle: Text(notification.message, style: const TextStyle(color: Colors.white70)),
                          trailing: Text(
                            DateFormat('yyyy-MM-dd hh:mm a').format(notification.timestamp),
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => Get.to(() => const SendNotificationScreen()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
