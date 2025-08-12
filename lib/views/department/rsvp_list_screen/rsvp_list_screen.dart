import 'package:flutter/material.dart';
import '../../../controllers/rsvp/rsvp_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/event_model.dart';
import '../navigation_drawer.dart';
import 'package:get/get.dart';

class RSVPListScreen extends StatelessWidget {
  final RSVPController controller = Get.put(RSVPController());

  RSVPListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Reservation List",
          style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
      ),
      drawer:  CustomNavigationDrawer(),
      backgroundColor: AppColors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Obx(() {
              if (controller.events.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              return DropdownButtonFormField<EventModel>(
                decoration: InputDecoration(
                  labelText: "Select Event",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: controller.events
                    .map((event) => DropdownMenuItem(
                  value: event,
                  child: Text(event.title),
                ))
                    .toList(),
                onChanged: (EventModel? selected) {
                  if (selected != null) {
                    controller.selectedEvent.value = selected;
                    controller.fetchRSVPList(selected.id);
                  }
                },
              );
            }),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.rsvpList.isEmpty) {
                  return const Center(
                      child: Text("No RSVPs",
                          style: TextStyle(color: Colors.black54)));
                }

                return ListView.builder(
                  itemCount: controller.rsvpList.length,
                  itemBuilder: (context, index) {
                    final user = controller.rsvpList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          backgroundImage: user.photoURL.isNotEmpty
                              ? NetworkImage(user.photoURL)
                              : null,
                          child: user.photoURL.isEmpty
                              ? Text(user.firstName[0])
                              : null,
                        ),
                        title: Text("${user.firstName} ${user.lastName}"),
                        subtitle: Text(user.email),
                        trailing:
                            const Icon(Icons.check_circle, color: Colors.green),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),

      /// 📌 Floating Action Button for Export Options
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => _showExportOptions(context),
        child: const Icon(Icons.download, color: Colors.white),
      ),
    );
  }

  /// 📌 Show Export Options (PDF/CSV)
  void _showExportOptions(BuildContext context) {
    Get.defaultDialog(
      title: "Export RSVP List",
      content: Column(
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text("Export to PDF"),
            onPressed: () {
              Get.back();
              controller.exportToPDF();
            },
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.table_chart),
            label: const Text("Export to CSV"),
            onPressed: () {
              Get.back();
              controller.exportToCSV();
            },
          ),
        ],
      ),
    );
  }
}
