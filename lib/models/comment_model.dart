import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String userId;
  final double rating;
  final String text;
  final DateTime timestamp;
  String? userName;
  final List<ReplyModel> replies;

  CommentModel({
    required this.userId,
    required this.rating,
    required this.text,
    required this.timestamp,
    required this.replies,
    this.userName,
  });

  /// ✅ Add `copyWith` method
  CommentModel copyWith({
    String? userId,
    double? rating,
    String? text,
    DateTime? timestamp,
    List<ReplyModel>? replies,
  }) {
    return CommentModel(
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      replies: replies ?? List.from(this.replies), // Deep copy of replies list
    );
  }

  /// ✅ Convert Firestore document to `CommentModel`
  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      userId: map['userId'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      text: map['text'] ?? '',
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(), // Fallback if invalid
      replies: (map['replies'] as List<dynamic>?)
          ?.map((reply) => reply is Map<String, dynamic>
          ? ReplyModel.fromMap(reply)
          : ReplyModel.fromMap(reply as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }


  /// ✅ Convert `CommentModel` to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'rating': rating,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp), // ✅ Convert to Firestore Timestamp
      'replies': replies.map((reply) => reply.toMap()).toList(),
    };
  }

}

/// **Reply Model**
class ReplyModel {
  final String userId;
  final String text;
  final DateTime timestamp;

  ReplyModel({
    required this.userId,
    required this.text,
    required this.timestamp,
  });

  factory ReplyModel.fromMap(Map<String, dynamic> map) {
    return ReplyModel(
      userId: map['userId'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(), // Fallback if invalid
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'text': text,
      'timestamp': timestamp,
    };
  }
}
