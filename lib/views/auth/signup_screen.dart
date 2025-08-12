import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/authentication/authentication_controller.dart';
import '../../core/theme/app_colors.dart';
import '../student/navigation_menu.dart';
import 'login_screen.dart';

class SignUpController extends GetxController {
  var isPasswordHidden = true.obs;
  var selectedGender = "Male".obs;
}

class SignUpScreen extends StatelessWidget {
  final SignUpController controller = Get.put(SignUpController());
  final AuthenticationController authController =
      Get.put(AuthenticationController());

  final TextEditingController studentIdController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController levelController = TextEditingController();

  SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildTextField(
                      studentIdController, "Student ID", Icons.credit_card),
                  _buildTextField(
                      firstNameController, "First Name", Icons.person),
                  _buildTextField(
                      lastNameController, "Last Name", Icons.person),
                  _buildTextField(emailController, "Email", Icons.email),
                  _buildTextField(
                      departmentController, "Department", Icons.school),
                  _buildTextField(levelController, "Level", Icons.grade),
                  _buildGenderDropdown(),
                  _buildPasswordField(),
                  const SizedBox(height: 20),
                  Obx(() => _buildSignUpButton()),
                  const SizedBox(height: 20),
                  _buildLoginText(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: authController.isLoading.value
            ? null
            : () async {
                if (_validateInputs()) {
                  bool success = await authController.signUp(
                    studentIdController.text.trim(),
                    firstNameController.text.trim(),
                    lastNameController.text.trim(),
                    emailController.text.trim(),
                    passwordController.text.trim(),
                    departmentController.text.trim(),
                    levelController.text.trim(),
                    controller.selectedGender.value,
                  );

                  if (success) {
                    Get.offAll(() => const CustomNavigationBar());
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: authController.isLoading.value
              ? Colors.grey
              : AppColors.secondary.withOpacity(0.4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: authController.isLoading.value
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                "Sign Up",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white70),
              ),
      ),
    );
  }

  bool _validateInputs() {
    if (studentIdController.text.isEmpty ||
        firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        departmentController.text.isEmpty ||
        levelController.text.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return false;
    }

    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar("Error", "Invalid email format");
      return false;
    }

    if (passwordController.text.length < 6) {
      Get.snackbar("Error", "Password must be at least 6 characters long");
      return false;
    }

    return true;
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.only(top: 80, left: 20),
      height: 70,
      child: const Text(
        "Create Your Account",
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10,),
      child: Obx(() => Container(
            padding: const EdgeInsets.symmetric(horizontal: 159),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedGender.value,
                dropdownColor: AppColors.primary,
                style: const TextStyle(color: Colors.white),
                items: ["Male", "Female", "Other"].map((String gender) {
                  return DropdownMenuItem(
                    value: gender,
                    child: Text(gender,
                        style: const TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (newValue) {
                  controller.selectedGender.value = newValue!;
                },
              ),
            ),
          )),
    );
  }

  Widget _buildPasswordField() {
    return Obx(() => TextField(
          controller: passwordController,
          obscureText: controller.isPasswordHidden.value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            hintText: "Password",
            hintStyle: const TextStyle(color: Colors.white70),
            prefixIcon: const Icon(Icons.lock, color: Colors.white70),
            suffixIcon: IconButton(
              icon: Icon(
                controller.isPasswordHidden.value
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Colors.white70,
              ),
              onPressed: () {
                controller.isPasswordHidden.toggle();
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          style: const TextStyle(color: Colors.white),
        ));
  }

  Widget _buildLoginText() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: GestureDetector(
        onTap: () {
          Get.to(() => LoginScreen());
        },
        child: const Text(
          "Already have an account? Log in",
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
