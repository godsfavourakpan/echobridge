import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';

class UserController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var notifications = <NotificationModel>[].obs;
  var currentUser = Rx<UserModel?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  /// Fetch logged-in user data
  void fetchUserData() {
    final user = _auth.currentUser;
    if (user == null) return;

    _firestore.collection('users').doc(user.uid).snapshots().listen((doc) {
      if (doc.exists) {
        currentUser.value =
            UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);

        notifications.assignAll(
          (doc['notifications'] as List<dynamic>?)
              ?.asMap()
              .entries
              .map((entry) =>
              NotificationModel.fromMap(entry.value as Map<String, dynamic>, entry.key.toString()))
              .toList() ??
              [],
        );
      }
    });
  }

  /// Update user profile
  Future<void> updateUserProfile(String firstName, String lastName,
      String phone, String bio, String photoURL) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phone,
      'bio': bio,
      'photoURL': photoURL,
    });

    fetchUserData();
  }

  /// Upload Profile Picture to Firebase Storage
  Future<String> uploadProfilePicture(File imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return "";

      Reference ref =
          FirebaseStorage.instance.ref().child('profile_pictures/${user.uid}');
      UploadTask uploadTask = ref.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      Get.snackbar("Error", "Failed to upload image: $e");
      return "";
    }
  }

  /// Add a new notification
  Future<void> addNotification(String title, String message) async {
    final user = _auth.currentUser;
    if (user == null) return;

    var notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
    );

    await _firestore.collection('users').doc(user.uid).update({
      'notifications': FieldValue.arrayUnion([notification.toMap()])
    });

    fetchUserData();
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    var updatedNotifications = notifications.map((n) {
      if (n.id == notificationId) return n.copyWith(isRead: true);
      return n;
    }).toList();

    await _firestore.collection('users').doc(user.uid).update({
      'notifications': updatedNotifications.map((n) => n.toMap()).toList(),
    });

    notifications.assignAll(updatedNotifications);
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    notifications.removeWhere((n) => n.id == notificationId);

    await _firestore.collection('users').doc(user.uid).update({
      'notifications': notifications.map((n) => n.toMap()).toList(),
    });

    fetchUserData();
  }
}