import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/services/notification_services.dart';
import '../../models/comment_model.dart';
import '../../models/event_model.dart';

class EventController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var userId = "".obs;
  var isReserved = false.obs;
  var availableSpots = 100.obs;
  var events = <EventModel>[].obs;
  var favoriteEvents = <EventModel>[].obs;
  var pastEvents = <EventModel>[].obs;
  var upcomingEvents = <EventModel>[].obs;
  var comments = <CommentModel>[].obs;
  var isCheckedIn = false.obs;
  var isLoading = false.obs;
  var searchQuery = "".obs;
  var departmentEvents = <EventModel>[].obs; 
  var userDepartment = "".obs;static EventController get to => Get.find();

  final Map<String, TextEditingController> replyControllers = {};
  final Map<String, RxBool> showReplyFields = {};

  TextEditingController getReplyController(String commentId) {
    return replyControllers.putIfAbsent(commentId, () => TextEditingController());
  }

  RxBool getShowField(String commentId) {
    return showReplyFields.putIfAbsent(commentId, () => false.obs);
  }

  void clearReplyFields() {
    showReplyFields.forEach((key, value) {
      value.value = false;
    });
    replyControllers.forEach((key, controller) {
      controller.clear();
    });
  }

  @override
  void onInit() {
    super.onInit();
    fetchUserId();
    fetchAdminEvents();
    fetchPastEvents();
    fetchUpcomingEvents();
  }

  /// Check if the user has already checked in
  void checkIfCheckedIn(String eventId, List<String> attendees) {
    isCheckedIn.value = attendees.contains(userId.value);
  }

  void fetchUserId() async {
    final user = _auth.currentUser;
    if (user == null) {
      return;
    }

    userId.value = user.uid;

    DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId.value).get();

    if (userDoc.exists) {
      userDepartment.value = userDoc['department'] ?? "";

      fetchDepartmentEvents(); // Fetch events after department is known
    } else {
    }
  }


  /// Fetch and separate events into past & upcoming

  void fetchDepartmentEvents() async {
    isLoading.value = true;

    // ✅ Ensure user ID is set
    if (userId.value.isEmpty) {
      isLoading.value = false;
      return;
    }


    _firestore
        .collection('events')
        .where('organizer', isEqualTo: userId.value)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isEmpty) {
      } else {
      }

      var eventList = snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList();

      departmentEvents.assignAll(eventList);
      isLoading.value = false;
    });
  }



  /// **📌 Fetch Events from Firestore**
  void fetchAdminEvents() {
    isLoading.value = true;
    _firestore.collection('events').snapshots().listen((snapshot) {
      var eventList = snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList();
      events.assignAll(eventList);
      isLoading.value = false;
    });
  }

  /// **📌 Create a New Event**
  Future<void> createEvent(EventModel event) async {
    try {
      // ✅ Set the organizer field to the current user's UID
      event = event.copyWith(organizer: userId.value);

      DocumentReference newEventRef = await _firestore.collection('events').add(event.toMap());
      await newEventRef.update({'id': newEventRef.id});

      fetchDepartmentEvents(); // ✅ Refresh department events
      Get.snackbar("Success", "Event created successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to create event: $e");
    }
  }



  /// **📌 Edit an Existing Event**
  Future<void> editEvent(EventModel event) async {
    try {
      await _firestore.collection('events').doc(event.id).update(event.toMap());
      fetchDepartmentEvents();
      Get.snackbar("Success", "Event updated successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to update event: $e");
    }
  }

  /// **📌 Delete an Event**
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).delete();
      fetchDepartmentEvents();
      Get.snackbar("Success", "Event deleted successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to delete event: $e");
    }
  }

  /// Fetch Comments in Real-Time
  void fetchComments(String eventId) {
    _firestore.collection('events').doc(eventId).snapshots().listen((doc) {
      if (doc.exists) {
        var updatedEvent =
            EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        comments.assignAll(updatedEvent.comments);
      }
    });
  }

  Future<void> addComment(String eventId, String commentText, double rating) async {
    try {
      final newComment = CommentModel(
        text: commentText,
        userId: userId.value,
        timestamp: DateTime.now(),
        rating: rating,
        replies: [],
      );

      final eventRef = _firestore.collection('events').doc(eventId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(eventRef);
        if (!snapshot.exists) throw Exception("Event not found");

        final event = EventModel.fromMap(snapshot.data() as Map<String, dynamic>, snapshot.id);
        final updatedComments = List<CommentModel>.from(event.comments)..add(newComment);

        transaction.update(eventRef, {'comments': updatedComments.map((c) => c.toMap()).toList()});
      });
    } catch (e) {
      Get.snackbar("Error", "Couldn't post comment: $e");
    }
  }

  /// Check if the user has already RSVP’d
  Future<void> checkIfReserved(String eventId, List<String> attendees) async {
    isReserved.value = attendees.contains(userId.value);
  }

  /// Fetch RSVP'd Events in Real-Time
  void fetchFavoriteEvents() {
    _firestore
        .collection('users')
        .doc(userId.value)
        .snapshots()
        .listen((userDoc) async {
      List<dynamic> rsvpEventIds = userDoc['rsvps'] ?? [];

      if (rsvpEventIds.isEmpty) {
        favoriteEvents.clear();
        return;
      }

      QuerySnapshot eventSnapshot = await _firestore
          .collection('events')
          .where(FieldPath.documentId, whereIn: rsvpEventIds)
          .get();

      var eventList = eventSnapshot.docs
          .map((doc) =>
              EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      favoriteEvents.assignAll(eventList);
    });
  }

  /// RSVP to an Event (Instant UI Update)
  Future<void> rsvpToEvent(EventModel event) async {
    if (event.id.isEmpty) {
      Get.snackbar("Error", "Invalid event ID");
      return;
    }

    try {
      DocumentReference eventRef =
          _firestore.collection('events').doc(event.id);
      DocumentReference userRef =
          _firestore.collection('users').doc(userId.value);

      // ✅ Update event attendees
      await eventRef.update({
        'attendees': FieldValue.arrayUnion([userId.value]),
      });

      // ✅ Update user's RSVP list
      await userRef.update({
        'rsvps': FieldValue.arrayUnion([event.id]),
      });

      // ✅ Add Notification: "Your RSVP for [event] is confirmed!"
      await userRef.collection('notifications').add({
        'title': "Event Reminder!",
        'message':
            "Your RSVP for '${event.title}' is confirmed! Starts at ${DateFormat('hh:mm a').format(event.date)}.",
        'timestamp': FieldValue.serverTimestamp(),
        'eventId': event.id,
      });

      // ✅ Schedule a notification for 10 minutes before event
      scheduleEventReminder(event);

      Get.snackbar("Success", "Event reserved successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to RSVP: $e");
    }
  }

  /// Cancel RSVP
  Future<void> cancelRSVP(EventModel event) async {
    try {
      DocumentReference eventRef =
          _firestore.collection('events').doc(event.id);
      DocumentReference userRef =
          _firestore.collection('users').doc(userId.value);

      await eventRef.update({
        'attendees': FieldValue.arrayRemove([userId.value]),
      });

      await userRef.update({
        'rsvps': FieldValue.arrayRemove([event.id]),
        'attendedEvents': FieldValue.arrayUnion([event.id]),
      });

      favoriteEvents.removeWhere((e) => e.id == event.id);
      events.refresh();

      Get.snackbar("Success", "Reservation canceled");
    } catch (e) {
      Get.snackbar("Error", "Failed to cancel RSVP: $e");
    }
  }

  /// Fetch Event Details and Listen for Updates
  Future<void> fetchEventDetails(String eventId) async {
    try {
      _firestore.collection('events').doc(eventId).snapshots().listen((doc) {
        if (doc.exists) {
          EventModel updatedEvent =
              EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);

          int index = events.indexWhere((e) => e.id == updatedEvent.id);
          if (index != -1) {
            events[index] = updatedEvent;
          } else {
            events.add(updatedEvent);
          }
          events.refresh();
        }
      });
    } catch (e) {
      Get.snackbar("Error", "Failed to load event details: $e");
    }
  }

  /// Fetch past events from Firestore
  void fetchPastEvents() async {
    if (userId.value.isEmpty) return;

    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(userId.value).get();

    if (!userDoc.exists) return;

    List<dynamic> pastEventIds = userDoc['attendedEvents'] ?? [];

    if (pastEventIds.isEmpty) {
      pastEvents.clear();
      return;
    }

    QuerySnapshot eventSnapshot = await _firestore
        .collection('events')
        .where(FieldPath.documentId, whereIn: pastEventIds)
        .get();

    var eventList = eventSnapshot.docs
        .map((doc) =>
            EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    pastEvents.assignAll(eventList);
  }

  void fetchUpcomingEvents() async {
    if (userId.value.isEmpty) return;

    DocumentSnapshot userDoc =
    await _firestore.collection('users').doc(userId.value).get();

    if (!userDoc.exists) return;

    List<dynamic> upcomingEventIds = userDoc['rsvps'] ?? [];

    if (upcomingEventIds.isEmpty) {
      upcomingEvents.clear();
      return;
    }

    QuerySnapshot eventSnapshot = await _firestore
        .collection('events')
        .where(FieldPath.documentId, whereIn: upcomingEventIds)
        .get();

    var eventList = eventSnapshot.docs
        .map((doc) =>
        EventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    upcomingEvents.assignAll(eventList);
  }


  /// Add Comment Function
  Future<void> addReply(String eventId, CommentModel comment, String replyText) async {
    try {
      DocumentReference eventRef = _firestore.collection('events').doc(eventId);

      ReplyModel newReply = ReplyModel(
        userId: userId.value,
        text: replyText,
        timestamp: DateTime.now(),
      );

      EventModel updatedEvent = events.firstWhere((e) => e.id == eventId);
      List<CommentModel> updatedComments = List.from(updatedEvent.comments);

      int commentIndex = updatedComments.indexWhere((c) => c.text == comment.text);
      if (commentIndex != -1) {
        updatedComments[commentIndex] = updatedComments[commentIndex].copyWith(
          replies: [...updatedComments[commentIndex].replies, newReply],
        );
      }

      await eventRef.update({
        'comments': updatedComments.map((c) => c.toMap()).toList(),
      });

      fetchEventDetails(eventId);
    } catch (e) {
      Get.snackbar("Error", "Failed to add reply: $e");
    }
  }



  /// Check-In Logic
  Future<void> checkInToEvent(EventModel event) async {
    if (isCheckedIn.value) return;

    try {
      DocumentReference eventRef =
          _firestore.collection('events').doc(event.id);
      DocumentReference userRef =
          _firestore.collection('users').doc(userId.value);

      await eventRef.update({
        'attendees': FieldValue.arrayUnion([userId.value]),
      });

      await userRef.update({
        'attendedEvents': FieldValue.arrayUnion([event.id]),
      });

      isCheckedIn.value = true;

      Get.snackbar("Success", "You have checked in successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to check in: $e");
    }
  }

  void scheduleEventReminder(EventModel event) async {
    DateTime now = DateTime.now();
    DateTime reminderTime = event.date.subtract(const Duration(minutes: 10));

    if (reminderTime.isAfter(now)) {
      await NotificationService.scheduleNotification(
        event.id.hashCode,
        "Upcoming Event",
        "Your event '${event.title}' starts in 10 minutes!",
        reminderTime,
      );
    }
  }
}
