import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../models/event_model.dart';

class CheckInScreen extends StatelessWidget {
  final EventModel event;
  final EventController eventController = Get.find<EventController>();

  CheckInScreen({required this.event, super.key});

  @override
  Widget build(BuildContext context) {
    eventController.checkIfCheckedIn(event.id, event.attendees);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title:
            const Text("Event Check-In", style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                event.imageURL,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              event.title,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "Date: ${event.date.toLocal().toString().split(' ')[0]}",
              style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Center(
              child: Obx(() {
                bool isCheckedIn = eventController.isCheckedIn.value;

                return ElevatedButton(
                  onPressed: isCheckedIn
                      ? null
                      : () => eventController.checkInToEvent(event),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCheckedIn ? Colors.grey : Colors.green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    isCheckedIn ? "Checked In" : "Check-In",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
