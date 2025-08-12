import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:csv/csv.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';

class AttendanceController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  var events = <EventModel>[].obs;
  var selectedEvent = Rxn<EventModel>();
  var attendanceList = <UserModel>[].obs;
  var searchQuery = "".obs;
  var isLoading = false.obs;
  var userId = "".obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserId(); // Fetch user ID first, then fetch events
  }

  /// ✅ Fetch Logged-in User ID
  void fetchUserId() async {
    final user = _auth.currentUser;
    if (user != null) {
      userId.value = user.uid;
      fetchEvents(); // Fetch events **after** UID is retrieved
    }
  }

  /// ✅ Fetch Events Created by the Logged-in User (Admin)
  void fetchEvents() async {
    try {
      if (userId.value.isEmpty) return; // Ensure userId is set before fetching

      QuerySnapshot eventSnapshot = await _firestore
          .collection('events')
          .where('organizer', isEqualTo: userId.value) // 🔥 Use UID instead of department
          .get();

      events.assignAll(eventSnapshot.docs
          .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList());
    } catch (e) {
      Get.snackbar("Error", "Failed to load events: $e");
    }
  }

  /// ✅ Fetch Attendance List for Selected Event
  void fetchAttendanceList(String eventId) async {
    try {
      isLoading.value = true;

      QuerySnapshot userSnapshot = await _firestore
          .collection('users')
          .where('attendedEvents', arrayContains: eventId)
          .get();

      if (userSnapshot.docs.isEmpty) {
        attendanceList.clear();
      } else {
        attendanceList.assignAll(userSnapshot.docs
            .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", "Failed to fetch attendance: $e");
    }
  }

  /// Get Storage Path Based on Platform
  Future<String> getStoragePath(String fileName) async {
    Directory? directory;

    if (kIsWeb) {
      throw UnsupportedError("Downloading files is not supported on Web.");
    } else if (Platform.isAndroid) {
      directory = await getApplicationDocumentsDirectory(); // ✅ Use safer path
    } else if (Platform.isIOS || Platform.isMacOS) {
      directory = await getApplicationDocumentsDirectory();
    } else if (Platform.isWindows || Platform.isLinux) {
      directory = await getDownloadsDirectory();
    }

    if (directory == null) {
      throw Exception("Failed to get storage directory.");
    }

    return "${directory.path}/$fileName";
  }

  /// 📊 Export Attendance List to CSV
  Future<void> exportToCSV() async {
    if (attendanceList.isEmpty) {
      Get.snackbar("Error", "No attendance data to export!");
      return;
    }

    List<List<dynamic>> csvData = [
      ["First Name", "Last Name", "Email", "Phone"]
    ];

    for (var user in attendanceList) {
      csvData.add([user.firstName, user.lastName, user.email, user.phoneNumber]);
    }

    String csv = const ListToCsvConverter().convert(csvData);

    try {
      String path = await getStoragePath("Attendance_Report.csv");
      final file = File(path);
      await file.writeAsString(csv);
      Get.snackbar("Success", "CSV exported successfully!\nSaved at: $path");
    } catch (e) {
      Get.snackbar("Error", "Failed to save CSV: $e");
    }
  }

  /// 📄 Export Attendance List to PDF
  Future<void> exportToPDF() async {
    if (attendanceList.isEmpty) {
      Get.snackbar("Error", "No attendance data to export!");
      return;
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Text("Attendance Report", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                context: context,
                data: [
                  ["First Name", "Last Name", "Email", "Phone"],
                  ...attendanceList.map((user) => [user.firstName, user.lastName, user.email, user.phoneNumber]),
                ],
              ),
            ],
          );
        },
      ),
    );

    try {
      String path = await getStoragePath("Attendance_Report.pdf");
      final file = File(path);
      await file.writeAsBytes(await pdf.save());
      Get.snackbar("Success", "PDF exported successfully!\nSaved at: $path");
    } catch (e) {
      Get.snackbar("Error", "Failed to save PDF: $e");
    }
  }
}
