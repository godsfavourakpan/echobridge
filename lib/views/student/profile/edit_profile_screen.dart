import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../controllers/user/user_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_images.dart';

class EditProfileScreen extends StatelessWidget {
  final UserController userController = Get.find<UserController>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final RxString profileImageUrl = "".obs;

  EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = userController.currentUser.value!;
    firstNameController.text = user.firstName;
    lastNameController.text = user.lastName;
    emailController.text = user.email;
    phoneController.text = user.phoneNumber;
    bioController.text = user.bio;
    profileImageUrl.value = user.photoURL;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "Edit Profile",
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  Obx(() => CircleAvatar(
                        radius: 50,
                        backgroundImage: profileImageUrl.value.isNotEmpty
                            ? NetworkImage(profileImageUrl.value)
                            : const AssetImage(AppImages.profile)
                                as ImageProvider,
                      )),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                          color: AppColors.eventCardBackground, shape: BoxShape.circle),
                      child: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.black),
                        onPressed: () => _uploadProfilePicture(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField("First Name", firstNameController),
            const SizedBox(height: 12),
            _buildTextField("Last Name", lastNameController),
            const SizedBox(height: 12),
            _buildTextField("Email", emailController, isEnabled: false),
            const SizedBox(height: 12),
            _buildTextField("Phone Number", phoneController),
            const SizedBox(height: 12),
            _buildTextField("Bio", bioController, maxLines: 3),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[800],
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Save Changes",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
            SizedBox(height: 20,)
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isEnabled = true, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.eventCardBackground,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: isEnabled,
          maxLines: maxLines,
          style: const TextStyle(color: AppColors.eventCardBackground, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.2),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.eventCardBackground)),
          ),
        ),
      ],
    );
  }

  Future<void> _uploadProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      String imageUrl =
          await userController.uploadProfilePicture(File(image.path));
      profileImageUrl.value = imageUrl;
    }
  }

  Future<void> _saveChanges() async {
    await userController.updateUserProfile(
      firstNameController.text.trim(),
      lastNameController.text.trim(),
      phoneController.text.trim(),
      bioController.text.trim(),
      profileImageUrl.value,
    );

    Get.back();
    Get.snackbar("Success", "Profile updated successfully!");
  }
}
