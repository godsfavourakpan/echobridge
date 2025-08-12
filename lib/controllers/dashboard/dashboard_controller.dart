import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/event_model.dart';

class DashboardController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var totalEvents = 0.obs;
  var upcomingEvents = 0.obs;
  var pastEvents = 0.obs;
  var totalRSVPs = 0.obs;
  var recentEvents = <EventModel>[].obs;
  var userDepartment = "".obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserDepartment();
  }

  /// **Fetch Current Admin’s Department**
  void fetchUserDepartment() async {
    try {
      isLoading.value = true;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        userDepartment.value = userDoc['uid'] ?? "";
        fetchDashboardData();
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to load user data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// **Fetch Department-Specific Events for Dashboard Stats**
  void fetchDashboardData() async {
    if (userDepartment.isEmpty) return;

    try {
      isLoading.value = true;
      QuerySnapshot eventsSnapshot = await _firestore.collection('events')
          .where('organizer', isEqualTo: userDepartment.value)
          .get();

      DateTime now = DateTime.now();

      var departmentEvents = eventsSnapshot.docs
          .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // **Update Stats**
      totalEvents.value = departmentEvents.length;
      upcomingEvents.value = departmentEvents.where((event) => event.date.isAfter(now)).length;
      pastEvents.value = departmentEvents.where((event) => event.date.isBefore(now)).length;

      // **Fetch RSVP Count (only for department events)**
      QuerySnapshot usersSnapshot = await _firestore.collection('users').get();
      int totalRSVPCount = usersSnapshot.docs.fold(0, (sum, doc) {
        var rsvps = (doc['rsvps'] as List<dynamic>?) ?? [];
        return sum + rsvps.where((eventId) => departmentEvents.any((e) => e.id == eventId)).length;
      });

      totalRSVPs.value = totalRSVPCount;

      // **Fetch Recent Events (latest 3 upcoming department events)**
      recentEvents.assignAll(
        departmentEvents.where((event) => event.date.isAfter(now)).take(3).toList(),
      );
    } catch (e) {
      Get.snackbar("Error", "Failed to load dashboard data: $e");
      print("$e");
    } finally {
      isLoading.value = false;
    }
  }
}
