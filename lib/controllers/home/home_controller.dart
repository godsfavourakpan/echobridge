import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event_model.dart';

class HomeController extends GetxController {
  var events = <EventModel>[].obs;
  var organizedByDepartment = <EventModel>[].obs;
  var recommendedEvents = <EventModel>[].obs;
  var allEvents = <EventModel>[].obs;
  var userId = "".obs;
  var studentDepartment = "".obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserId();
  }

  /// Fetch Current User ID & Student Department
  void fetchUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      userId.value = user.uid;
      await fetchUserDepartment();
      await Future.delayed(const Duration(milliseconds: 300)); // Add delay to ensure dept is loaded
      fetchEvents();
    }
  }


  /// Fetch Student's Department from Firestore
  Future<void> fetchUserDepartment() async {
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId.value)
          .get();
      if (userDoc.exists) {
        studentDepartment.value = userDoc['department'] ?? "";
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to load user data: $e");
    }
  }

  /// Fetch events & filter based on department
  void fetchEvents() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('events').get();

      var eventList = snapshot.docs.map((doc) =>
          EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

      // ✅ Fetch organizers (admins) and their departments
      QuerySnapshot adminSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('level', isEqualTo: 'department') // Only fetch department admins
          .get();

      Map<String, String> adminDepartments = {}; // {uid: department}
      for (var doc in adminSnapshot.docs) {
        adminDepartments[doc.id] = doc['department'];
      }

      organizedByDepartment.assignAll(
        eventList.where((event) =>
        adminDepartments[event.organizer] == studentDepartment.value
        ).toList(),
      );

      recommendedEvents.assignAll(
        eventList.where((event) =>
        adminDepartments[event.organizer] == studentDepartment.value ||
            event.title.toLowerCase().contains(studentDepartment.value.toLowerCase()) ||
            event.description.toLowerCase().contains(studentDepartment.value.toLowerCase())
        ).toList(),
      );

      allEvents.assignAll(eventList);
    } catch (e) {
      Get.snackbar("Error", "Failed to load events: $e");
    }
  }

}
