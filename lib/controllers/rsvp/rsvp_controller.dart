import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/event_model.dart';
import '../../models/user_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class RSVPController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  var events = <EventModel>[].obs;
  var selectedEvent = Rxn<EventModel>();
  var rsvpList = <UserModel>[].obs;
  var isLoading = false.obs;
  var userId = "".obs;


  @override
  void onInit() {
    super.onInit();
    fetchUserId();
  }

  /// ✅ Fetch Logged-in User ID
  void fetchUserId() async {
    final user = _auth.currentUser;
    if (user != null) {
      userId.value = user.uid;
      fetchEvents();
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
          .map((doc) =>
          EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList());
    } catch (e) {
      Get.snackbar("Error", "Failed to load events: $e");
    }
  }

  /// ✅ Fetch RSVP List for Selected Event
  void fetchRSVPList(String eventId) async {
    try {
      isLoading.value = true;
      DocumentSnapshot eventDoc =
      await _firestore.collection('events').doc(eventId).get();

      if (!eventDoc.exists) {
        rsvpList.clear();
        isLoading.value = false;
        return;
      }

      List<dynamic> attendeeIds = eventDoc['attendees'] ?? [];

      if (attendeeIds.isEmpty) {
        rsvpList.clear();
        isLoading.value = false;
        return;
      }

      QuerySnapshot userSnapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: attendeeIds)
          .get();

      rsvpList.assignAll(userSnapshot.docs
          .map((doc) =>
          UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList());

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", "Failed to fetch RSVP list: $e");
    }
  }

  /// Get Storage Path Based on Platform
  Future<String> getStoragePath(String fileName) async {
    Directory? directory;

    if (kIsWeb) {
      throw UnsupportedError("Downloading files is not supported on Web.");
    } else if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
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

  /// 📊 Export RSVP List to CSV
  Future<void> exportToCSV() async {
    if (rsvpList.isEmpty) {
      Get.snackbar("Error", "No RSVPs to export!");
      return;
    }

    List<List<dynamic>> csvData = [
      ["First Name", "Last Name", "Email", "Phone"]
    ];

    for (var user in rsvpList) {
      csvData
          .add([user.firstName, user.lastName, user.email, user.phoneNumber]);
    }

    String csv = const ListToCsvConverter().convert(csvData);

    try {
      String path = await getStoragePath("RSVP_List.csv");
      final file = File(path);
      await file.writeAsString(csv);
      Get.snackbar("Success", "CSV exported successfully!\nSaved at: $path");
    } catch (e) {
      Get.snackbar("Error", "Failed to save CSV: $e");
    }
  }

  /// 📄 Export RSVP List to PDF
  Future<void> exportToPDF() async {
    if (rsvpList.isEmpty) {
      Get.snackbar("Error", "No RSVPs to export!");
      return;
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Text("RSVP List",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                context: context,
                data: [
                  ["First Name", "Last Name", "Email", "Phone"],
                  ...rsvpList.map((user) => [
                        user.firstName,
                        user.lastName,
                        user.email,
                        user.phoneNumber
                      ]),
                ],
              ),
            ],
          );
        },
      ),
    );

    try {
      String path = await getStoragePath("RSVP_List.pdf");
      final file = File(path);
      await file.writeAsBytes(await pdf.save());
      Get.snackbar("Success", "PDF exported successfully!\nSaved at: $path");
    } catch (e) {
      Get.snackbar("Error", "Failed to save PDF: $e");
    }
  }
}
