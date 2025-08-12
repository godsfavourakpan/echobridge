import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/comment_model.dart';
import '../../models/event_model.dart';

class CommentsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var events = <EventModel>[].obs;
  var selectedEvent = Rxn<EventModel>();
  var comments = <CommentModel>[].obs;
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

  /// ✅ Fetch Comments for the Selected Event
  void fetchComments(String eventId) async {
    try {
      isLoading.value = true;

      DocumentSnapshot eventDoc = await _firestore.collection('events').doc(eventId).get();

      if (!eventDoc.exists) {
        comments.clear();
        isLoading.value = false;
        return;
      }

      List<dynamic> commentData = eventDoc['comments'] ?? [];
      List<CommentModel> loadedComments = commentData.map((c) => CommentModel.fromMap(c)).toList();

      // 🔥 Fetch user names
      for (var comment in loadedComments) {
        final userDoc = await _firestore.collection('users').doc(comment.userId).get();

        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>;
          final firstName = data['firstName'] ?? '';
          final lastName = data['lastName'] ?? '';
          comment.userName = "$firstName $lastName".trim();
        } else {
          comment.userName = "Unknown User";
        }
      }

      comments.assignAll(loadedComments);
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", "Failed to fetch comments: $e");
    }
  }


  /// ✅ Delete a Comment from an Event
  Future<void> deleteComment(String eventId, CommentModel comment) async {
    try {
      DocumentReference eventRef = _firestore.collection('events').doc(eventId);

      List<CommentModel> updatedComments = List.from(comments);
      updatedComments.removeWhere((c) => c.text == comment.text && c.userId == comment.userId);

      await eventRef.update({
        'comments': updatedComments.map((c) => c.toMap()).toList(),
      });

      fetchComments(eventId);
      Get.snackbar("Success", "Comment deleted successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to delete comment: $e");
    }
  }
}
