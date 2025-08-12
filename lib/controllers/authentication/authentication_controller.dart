import 'package:echobridge/onboarding_screen.dart';
import 'package:echobridge/views/department/dashboard/dashboard_screen.dart';
import 'package:echobridge/views/student/navigation_menu.dart';
import 'package:get/get.dart';
import '../../data/repositories/authentication_repository.dart';
import '../../models/user_model.dart';
import '../../views/auth/login_screen.dart';

class AuthenticationController extends GetxController {
  static AuthenticationController instance = Get.find();
  final AuthenticationRepository _authRepo = AuthenticationRepository();
  var currentUser = Rxn<UserModel>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkRememberMe();
  }

  Future<bool> signUp(
      String studentId,
      String firstName,
      String lastName,
      String email,
      String password,
      String department,
      String level,
      String gender,
      ) async {
    try {
      isLoading.value = true;
      bool success = await _authRepo.signUp(studentId, firstName, lastName, email, password, department, level, gender);
      isLoading.value = false;
      return success;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", e.toString());
      return false;
    }
  }

  Future<bool> login(String email, String password, bool rememberMe) async {
    isLoading.value = true;

    UserModel? user = await _authRepo.login(email, password);
    if (user == null) {
      isLoading.value = false;
      return false;
    }

    currentUser.value = user;
    isLoading.value = false;

    if (rememberMe) {
      await _authRepo.saveUserSession(email, password);
    }

    if (instance.currentUser.value!.level == "admin") {
      Get.offAll(() => DashboardScreen());
    } else {
      Get.offAll(() => const CustomNavigationBar());
    }

    return true;
  }

  void checkRememberMe() async {
    Map<String, String>? savedCredentials = await _authRepo.getSavedSession();

    if (savedCredentials != null) {
      bool success = await login(savedCredentials['email']!, savedCredentials['password']!, true);

      if (success) {
        UserModel? user = currentUser.value;
        if (user != null) {
          Future.delayed(Duration.zero, () {
            if (_isAdmin(user.level)) {
              Get.offAll(() => DashboardScreen());
            } else {
              Get.offAll(() => const CustomNavigationBar());
            }
          });
          return;
        }
      }
    }

    Future.delayed(Duration.zero, () {
      Get.offAll(() => OnboardingScreen());
    });
  }

  Future<void> logout() async {
    await _authRepo.logout();
    currentUser.value = null;
    await _authRepo.clearSavedSession();
  }

  bool _isAdmin(String level) {
    return int.tryParse(level) == null;
  }
}
