import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/notification_model.dart';

class NotificationController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var userId = "".obs;
  var notifications = <NotificationModel>[].obs;
  var searchQuery = "".obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserId();
  }

  void fetchUserId() async {
    final user = _auth.currentUser;
    if (user != null) {
      userId.value = user.uid;
      fetchNotifications();
    }
  }

  void fetchNotifications() {
    if (userId.value.isEmpty) return;

    isLoading.value = true;
    _firestore.collection('users').doc(userId.value)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      notifications.assignAll(snapshot.docs.map((doc) =>
          NotificationModel.fromMap(doc.data(), doc.id)).toList());
    isLoading.value = false;
    }, onError: (error) {
      isLoading.value = false;
      Get.snackbar("Error", "Failed to fetch notifications: $error");
    });
  }

  void markAsRead(String notificationId) async {
    await _firestore.collection('users').doc(userId.value)
        .collection('notifications').doc(notificationId)
        .update({'read': true});
  }

  void deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('users').doc(userId.value)
          .collection('notifications').doc(notificationId)
          .delete();
      notifications.removeWhere((n) => n.id == notificationId);
      Get.snackbar("Success", "Notification deleted");
    } catch (e) {
      Get.snackbar("Error", "Failed to delete: $e");
    }
  }

  Future<void> sendNotification(String title, String message, String audience, DateTime? scheduledTime) async {
    if (userId.value.isEmpty) {
      Get.snackbar("Error", "User not logged in");
      return;
    }

    NotificationModel newNotification = NotificationModel(
      id: "", // Firestore will generate ID
      title: title,
      message: message,
      timestamp: scheduledTime ?? DateTime.now(),
      isRead: false,
    );

    try {
      if (audience == "All Students") {
        QuerySnapshot usersSnapshot = await _firestore.collection('users').get();
        for (var user in usersSnapshot.docs) {
          await _firestore.collection('users').doc(user.id)
              .collection('notifications').add(newNotification.toMap());
        }
      } else if (audience == "Specific Department") {
        DocumentSnapshot adminDoc = await _firestore.collection('users').doc(userId.value).get();
        String adminDepartment = adminDoc['department'] ?? '';

        QuerySnapshot departmentUsers = await _firestore.collection('users')
            .where('department', isEqualTo: adminDepartment)
            .get();

        for (var user in departmentUsers.docs) {
          await _firestore.collection('users').doc(user.id)
              .collection('notifications').add(newNotification.toMap());
        }
      } else if (audience == "Event Attendees") {
        QuerySnapshot eventSnapshot = await _firestore.collection('events')
            .where('organizer', isEqualTo: userId.value)
            .get();

        for (var event in eventSnapshot.docs) {
          List<dynamic> attendees = event['attendees'] ?? [];
          for (var attendeeId in attendees) {
            await _firestore.collection('users').doc(attendeeId)
                .collection('notifications').add(newNotification.toMap());
          }
        }
      }

      Get.snackbar("Success", "Notification sent successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to send notification: $e");
    }
  }
}
