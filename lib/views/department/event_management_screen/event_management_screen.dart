import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../event_form_screen/event_form_screen.dart';
import '../navigation_drawer.dart';

class EventManagementScreen extends StatelessWidget {
  final EventController eventController = Get.put(EventController());

  EventManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Event Management",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
      ),
      backgroundColor: AppColors.white,
      drawer: CustomNavigationDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// **🔎 Search Events**
            TextField(
              decoration: InputDecoration(
                hintText: "Search events...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (query) => eventController.searchQuery.value = query,
            ),
            const SizedBox(height: 16),

            /// List of Events (Department-Specific)**
            Expanded(
              child: Obx(() {
                if (eventController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                var filteredEvents = eventController.departmentEvents.where((event) {
                  final query = eventController.searchQuery.value.toLowerCase();
                  return event.title.toLowerCase().contains(query) ||
                      event.description.toLowerCase().contains(query);
                }).toList();

                if (filteredEvents.isEmpty) {
                  return const Center(child: Text("No events found"));
                }

                return ListView.builder(
                  itemCount: filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = filteredEvents[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          backgroundImage: event.imageURL.isNotEmpty
                              ? NetworkImage(event.imageURL)
                              : null,
                          child: event.imageURL.isEmpty ? const Icon(Icons.event, color: Colors.white) : null,
                        ),
                        title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${DateFormat('yyyy-MM-dd').format(event.date)} | ${event.location}"),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "edit") {
                              Get.to(() => EventFormScreen(event: event));
                            } else if (value == "delete") {
                              eventController.deleteEvent(event.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: "edit", child: Text("Edit")),
                            const PopupMenuItem(value: "delete", child: Text("Delete")),
                          ],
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

      /// **➕ Floating Button for Creating Events**
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => EventFormScreen()),
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
