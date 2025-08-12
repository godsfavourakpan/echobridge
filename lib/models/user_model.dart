import 'notification_model.dart';

class UserModel {
  final String uid;
  final String studentId;
  final String firstName;
  final String lastName;
  final String email;
  final String photoURL;
  final List<String> rsvps;
  final List<String> attendedEvents;
  final String gender;
  final String department;
  final String level;
  final String bio;
  final String phoneNumber;
  final List<NotificationModel> notifications;

  UserModel({
    required this.uid,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.photoURL,
    required this.rsvps,
    required this.attendedEvents,
    required this.gender,
    required this.department,
    required this.level,
    required this.bio,
    required this.phoneNumber,
    required this.notifications,
  });

  /// **Dynamically determine role (Student or Admin)**
  String get role {
    return RegExp(r'^\d+$').hasMatch(level) ? "student" : "admin";
  }

  /// Convert Firestore Document to UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: map['uid'] ?? '',
      studentId: documentId,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      photoURL: map['photoURL'] ?? '',
      rsvps: List<String>.from(map['rsvps'] ?? []),
      attendedEvents: List<String>.from(map['attendedEvents'] ?? []),
      gender: map['gender'] ?? '',
      department: map['department'] ?? '',
      level: map['level'] ?? '',
      bio: map['bio'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      notifications: (map['notifications'] as List<dynamic>?)
          ?.asMap()
          .entries
          .map((entry) => NotificationModel.fromMap(
        entry.value as Map<String, dynamic>,
        entry.key.toString(), // 🔥 Use index as ID
      ))
          .toList() ??
          [],
    );
  }

  /// Convert UserModel to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'studentId': studentId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'photoURL': photoURL,
      'rsvps': rsvps,
      'attendedEvents': attendedEvents,
      'gender': gender,
      'department': department,
      'level': level,
      'bio': bio,
      'phoneNumber': phoneNumber,
      'notifications': notifications.map((n) => n.toMap()).toList(),
    };
  }
}
