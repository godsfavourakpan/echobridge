import 'package:echobridge/views/auth/signup_screen.dart';
import 'package:echobridge/views/department/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/authentication/authentication_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../student/navigation_menu.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatelessWidget {
  final AuthenticationController authController = Get.put(AuthenticationController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool rememberMe = false.obs;

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome Back!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Login to continue",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            _buildTextField(emailController, Icons.email, "Email"),
            const SizedBox(height: 20),
            _buildTextField(passwordController, Icons.lock, "Password", isPassword: true),
            const SizedBox(height: 10),

            /// Forgot Password & Remember Me Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => Row(
                  children: [
                    Checkbox(
                      value: rememberMe.value,
                      onChanged: (value) => rememberMe.value = value!,
                      activeColor: AppColors.secondary,
                      checkColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    const Text("Remember Me",
                        style: TextStyle(color: Colors.white70)),
                  ],
                )),
                TextButton(
                  onPressed: () => Get.to(() => ForgotPasswordScreen()),
                  child: const Text("Forgot Password?",
                      style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),

            const SizedBox(height: 30),
            Obx(() => _buildLoginButton()),
            const SizedBox(height: 20),

            Center(
              child: TextButton(
                onPressed: () => Get.to(() => SignUpScreen()),
                child: const Text(
                  "Don't have an account? Sign Up",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Login Button
  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: AppColors.secondary.withOpacity(0.4),
        ),
        onPressed: authController.isLoading.value ? null : () => _loginUser(),
        child: authController.isLoading.value
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
          "Login",
          style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// Handle Login and Redirect Based on Role
  void _loginUser() async {
    bool success = await authController.login(
      emailController.text.trim(),
      passwordController.text.trim(),
      rememberMe.value,
    );

    if (success) {
      UserModel? user = authController.currentUser.value;

      if (user != null) {
        if (_isAdmin(user.level)) {
          Get.offAll(() =>  DashboardScreen());
        } else {
          Get.offAll(() => const CustomNavigationBar());
        }
      }
    }
  }

  /// Check if User is an Admin (Level is Non-Numeric)
  bool _isAdmin(String level) {
    return int.tryParse(level) == null; // If not a number, it's an admin
  }

  /// TextField Builder
  Widget _buildTextField(TextEditingController controller, IconData icon, String hint, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white70),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}