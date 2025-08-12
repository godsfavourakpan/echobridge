import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/event/event_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/event_model.dart';
import '../../student/home/event_details_screen.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final EventController eventController = Get.find<EventController>();

  EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => EventDetailsScreen(eventId: event.id)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.6,
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: AppColors.eventCardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                event.imageURL,
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    event.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 3),
                    Text(event.averageRating.toStringAsFixed(1),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ],
            ),
            Text(event.date.toLocal().toString().split(' ')[0],
                style: TextStyle(
                    color: Colors.white.withOpacity(0.7), fontSize: 12)),
            const SizedBox(height: 4),
            Obx(() {
              EventModel updatedEvent = eventController.events
                      .firstWhereOrNull((e) => e.id == event.id) ??
                  event;

              return Text(
                "${updatedEvent.attendees.length} attending",
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              );
            }),
            Obx(() {
              EventModel updatedEvent = eventController.events
                      .firstWhereOrNull((e) => e.id == event.id) ??
                  event;

              bool isReserved =
                  updatedEvent.attendees.contains(eventController.userId.value);

              return TextButton(
                onPressed: isReserved
                    ? null
                    : () => eventController.rsvpToEvent(event),
                child: Text(
                  isReserved ? "Reserved" : "RSVP",
                  style: const TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
