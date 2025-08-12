import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../controllers/event/event_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../student/attendance/check_in_screen.dart';
import '../../student/feedback/feedback_screen.dart';
import 'my_event_card.dart';

class FullEventsScreen extends StatelessWidget {
  final bool isUpcoming;
  final EventController eventController = Get.find<EventController>();

  FullEventsScreen({required this.isUpcoming, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: Text(
          isUpcoming ? "All Upcoming Events" : "All Past Events",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          final events = isUpcoming
              ? eventController.upcomingEvents
              : eventController.pastEvents;

          if (events.isEmpty) {
            return const Center(
              child: Text("No events found",
                  style: TextStyle(color: Colors.white70)),
            );
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return EventCardWidget(
                event: event,
                isUpcoming: isUpcoming,
                onTap: () {
                  if (isUpcoming) {
                    Get.to(() => CheckInScreen(event: event));
                  } else {
                    Get.to(() => FeedbackScreen(event: event));
                  }
                },
              );
            },
          );
        }),
      ),
    );
  }
}
