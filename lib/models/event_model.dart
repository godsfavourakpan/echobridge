import 'package:cloud_firestore/cloud_firestore.dart';
import 'comment_model.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final String imageURL;
  final String organizer;
  final List<String> attendees;
  final List<CommentModel> comments;
  final double averageRating;
  final int totalSpots;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.location,
    required this.imageURL,
    required this.organizer,
    required this.attendees,
    required this.comments,
    required this.averageRating,
    required this.totalSpots,
  });

  /// Add copyWith method
  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? location,
    String? imageURL,
    String? organizer,
    List<String>? attendees,
    List<CommentModel>? comments,
    double? averageRating,
    int? totalSpots,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      location: location ?? this.location,
      imageURL: imageURL ?? this.imageURL,
      organizer: organizer ?? this.organizer,
      attendees: attendees ?? this.attendees,
      comments: comments ?? this.comments,
      averageRating: averageRating ?? this.averageRating,
      totalSpots: totalSpots ?? this.totalSpots,
    );
  }

  /// Convert Firestore document to EventModel
  factory EventModel.fromMap(Map<String, dynamic> map, String documentId) {
    return EventModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: map['date'] is Timestamp
          ? (map['date'] as Timestamp).toDate()
          : DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(), // Fallback if invalid
      location: map['location'] ?? '',
      imageURL: map['imageURL'] ?? '',
      organizer: map['organizer'] ?? '',
      attendees: List<String>.from(map['attendees'] ?? []),
      comments: (map['comments'] as List<dynamic>?)
          ?.map((comment) => CommentModel.fromMap(comment))
          .toList() ??
          [],
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalSpots: map['totalSpots'] ?? 100,
    );
  }

  /// Convert EventModel to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'location': location,
      'imageURL': imageURL,
      'organizer': organizer,
      'attendees': attendees,
      'comments': comments.map((comment) => comment.toMap()).toList(),
      'averageRating': averageRating,
      'totalSpots': totalSpots,
    };
  }
}
