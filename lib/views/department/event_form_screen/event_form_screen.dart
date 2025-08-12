import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../models/event_model.dart';
import 'package:get/get.dart';

class EventFormScreen extends StatelessWidget {
  final EventModel? event;
  final EventController eventController = Get.find<EventController>();

  EventFormScreen({super.key, this.event});

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  @override
  Widget build(BuildContext context) {
    if (event != null) {
      titleController.text = event!.title;
      descriptionController.text = event!.description;
      locationController.text = event!.location;
      selectedDate.value = event!.date;
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          event == null ? "Create Event" : "Edit Event",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        leading: IconButton(onPressed: ()=> Get.back(), icon: Icon(CupertinoIcons.back, color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Event Title"),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Event Description"),
            ),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(labelText: "Location"),
            ),
            const SizedBox(height: 16),

            /// 📅 Select Date //
            Obx(() => ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title:
                      Text(DateFormat('yyyy-MM-dd').format(selectedDate.value)),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate.value,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) selectedDate.value = picked;
                  },
                )),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final newEvent = EventModel(
                  id: event?.id ?? '',
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  date: selectedDate.value,
                  location: locationController.text.trim(),
                  imageURL: '',
                  organizer: "Department",
                  attendees: [],
                  comments: [],
                  averageRating: 0.0,
                  totalSpots: 100,
                );

                if (event == null) {
                  eventController.createEvent(newEvent);
                } else {
                  eventController.editEvent(newEvent);
                }

                Get.back();
              },
              child: Text(event == null ? "Create Event" : "Update Event"),
            ),
          ],
        ),
      ),
    );
  }
}
