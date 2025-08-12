import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/home/home_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_images.dart';
import '../../../models/event_model.dart';
import '../../widgets/home/event_card.dart';
import '../../widgets/home/view_all_events_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text("Home",
            style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
        actions: [
          GestureDetector(
            onTap: () => Get.to(() => ProfileScreen()),
            child: const CircleAvatar(
              backgroundImage: AssetImage(AppImages.profile),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // const Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 16),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         "Discover the most",
              //         style: TextStyle(color: Colors.black, fontSize: 30), // Change to black
              //       ),
              //       Text(
              //         "Amazing Event",
              //         style: TextStyle(
              //           color: Colors.black, // Change to black
              //           fontSize: 30,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white24,
                  // Change to black
                  hintText: "Search events...",
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader(
                title: "Recommended for You",
                onViewAllTap: () => Get.to(() => ViewAllEventsScreen(
                      categoryTitle: "Recommended for You",
                      events: controller.recommendedEvents.toList(),
                    )),
              ),
              Obx(() => _buildEventList(controller.recommendedEvents.toList())),
              const SizedBox(height: 30),
              Obx(() {
                String departmentTitle =
                    "Organized by ${controller.studentDepartment.value} Department";
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      title: departmentTitle,
                      onViewAllTap: () => Get.to(() => ViewAllEventsScreen(
                            categoryTitle: departmentTitle,
                            events: controller.organizedByDepartment.toList(),
                          )),
                    ),
                    _buildEventList(controller.organizedByDepartment.toList()),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      {required String title, required VoidCallback onViewAllTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          GestureDetector(
            onTap: onViewAllTap,
            child: const Text(
              "View All",
              style: TextStyle(
                  color: AppColors.iconUnselectedColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventList(List<EventModel> events) {
    if (events.isEmpty) {
      return const Center(
        child: Text("No events found", style: TextStyle(color: Colors.white70)),
      );
    }
    return SizedBox(
      height: 270,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: events.length > 3 ? 3 : events.length,
        itemBuilder: (context, index) {
          return EventCard(event: events[index]);
        },
      ),
    );
  }
}
