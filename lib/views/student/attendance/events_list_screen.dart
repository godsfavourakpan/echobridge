import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/event_model.dart';
import '../../widgets/my_events/full_event_screen.dart';
import '../../widgets/my_events/my_event_card.dart';
import '../feedback/feedback_screen.dart';
import 'check_in_screen.dart';

class EventsListScreen extends StatelessWidget {
  final EventController eventController = Get.put(EventController());

  EventsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("My Events", style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,

        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          final upcomingEvents = eventController.upcomingEvents;
          final pastEvents = eventController.pastEvents;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (upcomingEvents.isNotEmpty) ...[
                  _buildSectionTitle("Upcoming Events", upcomingEvents.length),
                  const SizedBox(height: 10),
                  _buildEventsList(upcomingEvents, isUpcoming: true),
                  const SizedBox(height: 20),
                ],
                if (pastEvents.isNotEmpty) ...[
                  _buildSectionTitle("Past Events", pastEvents.length),
                  const SizedBox(height: 10),
                  _buildEventsList(pastEvents, isUpcoming: false),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionTitle(String title, int eventCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        if (eventCount > 3)
          TextButton(
            onPressed: () {
              if (title == "Upcoming Events") {
                Get.to(() => FullEventsScreen(isUpcoming: true));
              } else {
                Get.to(() => FullEventsScreen(isUpcoming: false));
              }
            },
            child: const Text("View All",
                style: TextStyle(color: Colors.blueAccent, fontSize: 14)),
          ),
      ],
    );
  }

  Widget _buildEventsList(List<EventModel> events, {required bool isUpcoming}) {
    final sortedEvents = List<EventModel>.from(events)
      ..sort((a, b) => a.date.compareTo(b.date));

    return Column(
      children: sortedEvents.take(3).map((event) {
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
      }).toList(),
    );
  }
}
