import 'package:echobridge/core/theme/app_colors.dart';
import 'package:echobridge/views/department/navigation_drawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/attendance_reports/attendance_reports_controller.dart';
import '../../../models/event_model.dart';

class AttendanceReportsScreen extends StatelessWidget {
  final AttendanceController attendanceController = Get.put(AttendanceController());

  AttendanceReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Attendance & Reports",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showExportOptions(context),
          ),
        ],
      ),
      drawer: CustomNavigationDrawer(),
      backgroundColor: AppColors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Event Selection Dropdown
            Obx(() {
              if (attendanceController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (attendanceController.events.isEmpty) {
                return const Center(child: Text("No events available"));
              }

              return DropdownButtonFormField<EventModel>(
                value: attendanceController.selectedEvent.value, // 👈 Add this line
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Select an event",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: attendanceController.events
                    .map((event) => DropdownMenuItem(
                  value: event,
                  child: Text(event.title),
                ))
                    .toList(),
                onChanged: (EventModel? event) {
                  if (event != null) {
                    attendanceController.selectedEvent.value = event;
                    attendanceController.fetchAttendanceList(event.id);
                  }
                },
              );
            }),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search student...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (query) => attendanceController.searchQuery.value = query,
            ),
            const SizedBox(height: 16),

            // Attendance List
            Expanded(
              child: Obx(() {
                if (attendanceController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (attendanceController.attendanceList.isEmpty) {
                  return const Center(child: Text("No attendance records found"));
                }

                final filteredList = attendanceController.attendanceList.where((user) {
                  final query = attendanceController.searchQuery.value.toLowerCase();
                  return user.firstName.toLowerCase().contains(query) ||
                      user.lastName.toLowerCase().contains(query) ||
                      user.email.toLowerCase().contains(query);
                }).toList();

                return ListView.builder(
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final user = filteredList[index];
                    return Card(
                      color: Colors.white60,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Text(user.firstName[0]),
                        ),
                        title: Text("${user.firstName} ${user.lastName}"),
                        subtitle: const Text("Checked-in: Yes"),
                        trailing: const Text("Time: 10:00 AM"),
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

  /// Show export options (CSV or PDF)
  void _showExportOptions(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text("Export to PDF"),
              onTap: () => attendanceController.exportToPDF(),
            ),
            ListTile(
              leading: const Icon(Icons.table_chart, color: Colors.blue),
              title: const Text("Export to CSV"),
              onTap: () => attendanceController.exportToCSV(),
            ),
          ],
        ),
      ),
    );
  }
}
