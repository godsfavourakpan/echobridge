import 'package:get/get.dart';
import 'package:echobridge/core/theme/app_colors.dart';
import 'package:echobridge/views/department/attendance_reports_screen/attendance_reports_screen.dart';
import 'package:echobridge/views/department/comments_feedback_screen/comments_feedback_screen.dart';
import 'package:echobridge/views/department/dashboard/dashboard_screen.dart';
import 'package:echobridge/views/department/event_management_screen/event_management_screen.dart';
import 'package:echobridge/views/department/notifications/notifications_management_screen.dart';
import 'package:echobridge/views/department/rsvp_list_screen/rsvp_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../controllers/authentication/authentication_controller.dart';
import '../auth/login_screen.dart';

class CustomNavigationDrawer extends StatelessWidget {
  final AuthenticationController authController = Get.find<AuthenticationController>();
  final GetStorage storage = GetStorage();
  final RxString selectedMenu = "".obs;

  CustomNavigationDrawer({super.key}) {
    selectedMenu.value = storage.read<String>("selectedMenu") ?? "Dashboard";
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      child: Drawer(
        backgroundColor: AppColors.white,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              buildHeader(),
              buildMenuItems(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Material(
      color: AppColors.primary,
      child: InkWell(
        child: Container(
          padding: EdgeInsets.only(
            top: 24 + Get.mediaQuery.padding.top,
            bottom: 24,
          ),
          child: Obx(() {
            final user = authController.currentUser.value;

            if (user == null) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            return Column(
              children: [
                Text(
                  user.department.isNotEmpty ? user.department : 'Department Name',
                  style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  user.email.isNotEmpty ? user.email : 'departmentemail@gmail.com',
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget buildMenuItems() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          buildMenuItem("Dashboard", Icons.home, DashboardScreen()),
          const Divider(color: Colors.black54, thickness: 1.2),
          buildMenuItem("Event Management", Icons.event, EventManagementScreen()),
          buildMenuItem("RSVP List", Icons.list, RSVPListScreen()),
          const Divider(color: Colors.black54, thickness: 1.2),
          buildMenuItem("Notifications Management", Icons.notifications, NotificationsManagementScreen()),
          buildMenuItem("Comments & Feedback", Icons.comment, CommentsFeedbackScreen()),
          buildMenuItem("Attendance & Reports", Icons.assignment, AttendanceReportsScreen()),
          const Divider(color: Colors.black54, thickness: 1.2),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            onTap: () async {
              await authController.logout();
              storage.remove("selectedMenu");
              Get.offAll(() => LoginScreen());
            },
          ),
        ],
      ),
    );
  }

  Widget buildMenuItem(String title, IconData icon, Widget screen) {
    return Obx(() {
      final isSelected = selectedMenu.value == title;
      return ListTile(
        leading: Icon(icon, color: isSelected ? AppColors.iconSelectedColor : AppColors.iconUnselectedColor),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        title: Text(
          title,
          style: TextStyle(
              color: isSelected ? AppColors.iconSelectedColor : AppColors.iconUnselectedColor,
              fontSize: 18,
              fontWeight: FontWeight.w600),
        ),
        tileColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          selectedMenu.value = title;
          storage.write("selectedMenu", title); // ✅ Save selected item
          Future.delayed(const Duration(milliseconds: 100), () {
            Get.offAll(() => screen);
          });
        },
      );
    });
  }
}
