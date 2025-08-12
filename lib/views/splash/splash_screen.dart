import 'package:flutter/material.dart';
import '../../controllers/authentication/authentication_controller.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final AuthenticationController authController = Get.find();

  @override
  void initState() {
    super.initState();
    _navigateUser();
  }

  void _navigateUser() {
    authController.checkRememberMe();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}
