import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../controllers/dashboard/dashboard_controller.dart';
import '../navigation_drawer.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatelessWidget {
  final DashboardController controller = Get.put(DashboardController());

  DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
      ),
      drawer:  CustomNavigationDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Overview", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            /// 📌 Stats Row 1
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => _buildStatCard("Total Events", controller.totalEvents.toString(), Colors.orange)),
                Obx(() => _buildStatCard("Upcoming Events", controller.upcomingEvents.toString(), Colors.green)),
              ],
            ),
            const SizedBox(height: 16),

            /// 📌 Stats Row 2
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => _buildStatCard("Past Events", controller.pastEvents.toString(), Colors.red)),
                Obx(() => _buildStatCard("Total RSVPs", controller.totalRSVPs.toString(), Colors.blue)),
              ],
            ),
            const SizedBox(height: 24),

            /// 📌 Recent Events
            const Text("Recent Events", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                if (controller.recentEvents.isEmpty) {
                  return const Center(child: Text("No recent events", style: TextStyle(color: Colors.white70)));
                }
                return ListView.builder(
                  itemCount: controller.recentEvents.length,
                  itemBuilder: (context, index) {
                    final event = controller.recentEvents[index];
                    return Card(
                      child: ListTile(
                        title: Text(event.title),
                        subtitle: Text("Date: ${DateFormat('yyyy-MM-dd').format(event.date)}"),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          // TODO: Navigate to event details
                        },
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Stats Card Widget
  Widget _buildStatCard(String title, String count, Color color) {
    return Expanded(
      child: Card(
        color: color,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
              const SizedBox(height: 8),
              Text(
                count,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
