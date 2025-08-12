import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

class AuthenticationRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// **🔹 Sign Up**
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
      if (password.length < 6) {
        Get.snackbar("Error", "Password must be at least 6 characters long.");
        return false;
      }

      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      String uid = userCredential.user!.uid;

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'studentId': studentId,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'photoURL': '',
        'rsvps': [],
        'attendedEvents': [],
        'gender': gender,
        'department': department,
        'level': level,
        'bio': '',
        'phoneNumber': '',
        'notifications': [],
      });

      Get.snackbar("Success", "Account created successfully!");
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to sign up: $e");
      return false;
    }
  }

  Future<UserModel?> login(String email, String password) async {
    try {
      UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      String uid = userCredential.user!.uid;

      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        Get.snackbar("Error", "User not found in Firestore!");
        return null;
      }

      // ✅ Convert Firestore data into UserModel
      UserModel user = UserModel.fromMap(userDoc.data() as Map<String, dynamic>, userDoc.id);

      return user;
    } catch (e) {
      Get.snackbar("Error", "Login failed: $e");
      return null;
    }
  }

  /// **🔹 Save User Session (Remember Me)**
  Future<void> saveUserSession(String email, String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', email);
    await prefs.setString('password', password);
  }

  /// **🔹 Retrieve Saved Session**
  Future<Map<String, String>?> getSavedSession() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('email');
    String? password = prefs.getString('password');
    if (email != null && password != null) {
      return {'email': email, 'password': password};
    }
    return null;
  }

  /// **🔹 Clear Saved Session**
  Future<void> clearSavedSession() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('password');
  }

  /// **🔹 Logout**
  Future<void> logout() async {
    await _auth.signOut();
  }
}
