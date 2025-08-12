import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/event_model.dart';

class EventDetailsScreen extends StatelessWidget {
  final String eventId;
  final EventController eventController = Get.find<EventController>();

  EventDetailsScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    eventController.fetchEventDetails(eventId);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text("Details",
            style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: EdgeInsets.all(4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Obx(() {
              EventModel? event = eventController.events
                  .firstWhereOrNull((e) => e.id == eventId);

              if (event == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                        color: AppColors.eventCardBackground,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(event.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                              color: AppColors.eventCardBackground, fontSize: 14)),
                      const SizedBox(width: 4),
                      Text("(${event.comments.length} reviews)",
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      event.imageURL,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildIcon(Icons.calendar_today_rounded),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.date.toLocal().toString().split(' ')[0],
                            style: const TextStyle(
                                color: AppColors.eventCardBackground,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text("08:00 pm - 03:00 am",
                              style: TextStyle(
                                  color: Colors.black87, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF322B54),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "About",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ReadMoreText(
                          event.description,
                          trimLines: 5,
                          trimMode: TrimMode.Line,
                          trimCollapsedText: 'Show More',
                          trimExpandedText: 'Show Less',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                          moreStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800),
                          lessStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
      bottomNavigationBar: Obx(() {
        EventModel? event =
            eventController.events.firstWhereOrNull((e) => e.id == eventId);
        if (event == null) return const SizedBox();

        return Container(
          height: 120,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFF322B54),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${event.totalSpots - event.attendees.length} Spots left",
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              ElevatedButton(
                onPressed:
                    event.attendees.contains(eventController.userId.value)
                        ? null
                        : () => eventController.rsvpToEvent(event),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      event.attendees.contains(eventController.userId.value)
                          ? Colors.grey
                          : AppColors.primary.withOpacity(0.8),
                ),
                child: Text(
                    event.attendees.contains(eventController.userId.value)
                        ? "Reserved"
                        : "RSVP",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}
