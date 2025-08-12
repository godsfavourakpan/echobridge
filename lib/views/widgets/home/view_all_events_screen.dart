import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/event_model.dart';
import '../../student/home/event_details_screen.dart';
import 'event_card.dart';

class ViewAllEventsScreen extends StatelessWidget {
  final String categoryTitle;
  final List<EventModel> events;

  const ViewAllEventsScreen(
      {required this.categoryTitle, required this.events, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(categoryTitle, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w500)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: events.isEmpty
            ? const Center(
                child: Text("No events available",
                    style: TextStyle(color: Colors.white70)),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemCount: events.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Get.to(
                        () => EventDetailsScreen(eventId: events[index].id)),
                    child: EventCard(event: events[index]),
                  );
                },
              ),
      ),
    );
  }
}
