import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/authentication/authentication_controller.dart';
import '../../../controllers/user/user_controller.dart';
import '../../../core/utils/app_images.dart';
import '../../auth/login_screen.dart';
import '../home/event_rsvp_screen.dart';
import '../notifications/notification_settings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AuthenticationController authController =
      Get.find<AuthenticationController>();
  final UserController userController = Get.put(UserController());

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(
            color: AppColors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.white),

        backgroundColor: AppColors.primary,
      ),
      body: Obx(() {
        final user = userController.currentUser.value;

        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.eventCardBackground
                ),
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: user.photoURL.isNotEmpty
                      ? NetworkImage(user.photoURL) as ImageProvider
                      : const AssetImage(AppImages.profile),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "${user.firstName} ${user.lastName}",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.eventCardBackground
                    ),
              ),
              Text(
                user.email,
                style: const TextStyle(fontSize: 16, color: AppColors.eventCardBackground
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${user.department} - ${user.level} Level",
                style: const TextStyle(fontSize: 14, color: AppColors.eventCardBackground
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.to(() => EditProfileScreen()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Edit Profile",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 30),
              ListTile(
                leading: const Icon(Icons.event, color: AppColors.secondary),
                title: const Text("My Events", style: TextStyle(fontWeight: FontWeight.w700, ),),
                onTap: () => Get.to(() => FavoritesScreen()),
                tileColor: AppColors.primary.withOpacity(0.65),
              ),
              const SizedBox(height: 20,),
              ListTile(
                leading: const Icon(Icons.settings, color: AppColors.secondary),
                title: const Text("Settings", style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => Get.to(() => const NotificationSettingsScreen()),
                tileColor: AppColors.primary.withOpacity(0.65),
              ),
              const SizedBox(height: 20,),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout", style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () async {
                  await authController.logout();
                  Get.offAll(() => LoginScreen());
                },
                tileColor: AppColors.primary.withOpacity(0.65),
              ),
            ],
          ),
        );
      }),
    );
  }
}
