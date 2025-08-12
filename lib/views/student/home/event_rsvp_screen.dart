import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_images.dart';
import '../../../models/event_model.dart';
import 'event_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final EventController eventController = Get.put(EventController());

  FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    eventController.fetchFavoriteEvents();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("Favorites",
            style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (eventController.favoriteEvents.isEmpty) {
            return const Center(
                child: Text(
              "No Reservations Made",
              style: TextStyle(
                  color: AppColors.eventCardBackground,
                  fontSize: 30,
                  fontWeight: FontWeight.bold),
            ));
          }

          return ListView.builder(
            itemCount: eventController.favoriteEvents.length,
            itemBuilder: (context, index) {
              final EventModel event = eventController.favoriteEvents[index];

              return GestureDetector(
                onTap: () =>
                    Get.to(() => EventDetailsScreen(eventId: event.id)),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.eventCardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: event.imageURL.startsWith('http')
                              ? Image.network(
                                  event.imageURL,
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(AppImages.imagePlaceholder,
                                  width: 160, height: 160, fit: BoxFit.cover),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event.title,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              Text(
                                  event.date.toLocal().toString().split(' ')[0],
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 14)),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () =>
                                    eventController.cancelRSVP(event),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                ),
                                child: const Text("Cancel Reservation",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
