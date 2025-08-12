import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/comment_model.dart';
import '../models/notification_model.dart';

class FirestoreSetup {

  static Future<void> _addEvents() async {

    final eventData = [
      {
        "title": "Sports Day",
        "description": "A fun-filled day of sports competitions.",
        "date": Timestamp.fromDate(DateTime(2025, 10, 1)),
        "location": "University Field",
        "imageURL": "https://i.imgur.com/0CwCsb0.jpg",
        "organizer": "Sports Committee",
        "attendees": [],
        "totalSpots": 300,
        "averageRating": 4.8,
        "comments": []
      },
      {
        "title": "Debate Championship",
        "description": "Inter-faculty debate competition.",
        "date": Timestamp.fromDate(DateTime(2025, 11, 10)),
        "location": "Lecture Hall A",
        "imageURL": "https://i.imgur.com/vKsXFMG.jpg",
        "organizer": "Debate Club",
        "attendees": [],
        "totalSpots": 75,
        "averageRating": 4.4,
        "comments": []
      },
      {
        "title": "Hackathon Challenge",
        "description": "24-hour coding competition for developers.",
        "date": Timestamp.fromDate(DateTime(2025, 12, 5)),
        "location": "Tech Park",
        "imageURL": "https://i.imgur.com/sX9M2wF.jpg",
        "organizer": "Dev Community",
        "attendees": [],
        "totalSpots": 60,
        "averageRating": 4.9,
        "comments": []
      },
      {
        "title": "Science Fair",
        "description": "Exhibition of scientific discoveries and projects.",
        "date": Timestamp.fromDate(DateTime(2026, 1, 15)),
        "location": "Science Hall",
        "imageURL": "https://i.imgur.com/ZHjxvRm.jpg",
        "organizer": "STEM Club",
        "attendees": [],
        "totalSpots": 90,
        "averageRating": 4.7,
        "comments": []
      },
      {
        "title": "Career Fair",
        "description":
            "Are you looking for job opportunities, internships, or career guidance? The Career Fair 2025 is the perfect place to meet industry professionals, recruiters, and hiring managers from top companies across multiple industries, including technology, finance, healthcare, marketing, and more. This one-day event will give students and job seekers an exclusive opportunity to interact with company representatives, explore potential career paths, and even secure job offers on the spot!\nAttendees can participate in resume workshops where experts will help optimize CVs for applicant tracking systems (ATS) and provide personalized feedback. Mock interview sessions will prepare job seekers for real-world interview scenarios, ensuring they make a strong impression on potential employers. Career coaches will also be available to provide guidance on career transitions, upskilling opportunities, and personal branding.\nThe event will feature company booths where recruiters will provide information on available roles, company culture, and application processes. There will also be networking zones for one-on-one conversations, allowing attendees to make valuable professional connections.\nThroughout the day, keynote speakers and industry leaders will share insights on job market trends, the future of work, and in-demand skills that employers are looking for. Additionally, there will be exclusive panel discussions on remote work opportunities, freelancing as a career, and navigating the gig economy.\nWhether you’re a fresh graduate, an experienced professional seeking new opportunities, or someone looking to switch careers, the Career Fair 2025 is an event that can open doors to countless possibilities!",
        "date": Timestamp.fromDate(DateTime(2026, 2, 20)),
        "location": "University Lobby",
        "imageURL": "https://i.imgur.com/F9QR9HQ.jpg",
        "organizer": "Career Services",
        "attendees": [],
        "totalSpots": 150,
        "averageRating": 4.6,
        "comments": []
      }
    ];

  }
}

class DatabaseInitializer {
  static Future<void> initializeUserData() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    // 🔹 Mock User Data for Departments
    final List<Map<String, dynamic>> users = [
      {
        "uid": "RPL7IBtAsaSxKWp7zTS2iDZhklv1",
        "studentId": "",
        "firstName": "Career Services",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Career Services",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "LhKJHnvzNwXgUZ4y0AXrB32GZvv2",
        "studentId": "",
        "firstName": "Academic Communications",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Academic Communications",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "yQo5Qs4HTCh3gPZWQumQk3QjkHf1",
        "studentId": "",
        "firstName": "Clubs",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Clubs",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "UNyuChiFplZND4agvbhXOPXWmM13",
        "studentId": "",
        "firstName": "Guidance and Counseling Unit",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Guidance and Counseling Unit",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "dZgQCf7mKbQ6bukANbCj9HnWdKJ2",
        "studentId": "",
        "firstName": "Law Student Society",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Law Student Society",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "bPkrxP4N4QX44F9fBwOp28QUaCq2",
        "studentId": "",
        "firstName": "Hostel",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Hostel",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
      {
        "uid": "rqLAsLQ1uOcYyeI5pVknck36cRI3",
        "studentId": "",
        "firstName": "Department of Economics",
        "lastName": "",
        "email": "",
        "photoURL": "",
        "rsvps": <String>[],
        "attendedEvents": <String>[],
        "gender": "",
        "department": "Department of Economics",
        "level": "department",
        "bio": "",
        "phoneNumber": "",
        "notifications": <NotificationModel>[],
      },
    ];

    try {
      for (var user in users) {
        await firestore.collection('users').doc(user['uid']).set(user);
      }
      print('User data initialized successfully.');
    } catch (e) {
      print('Error initializing user data: $e');
    }
  }

  static Future<void> initializeEventData() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    // 🔹 Mock Event Data for University Departments
    final List<Map<String, dynamic>> events = [
      {
        "id": "evt_tedx_networks",
        "title": "TEDx: Ted talk on networks",
        "description": "An insightful TEDx talk exploring the importance and structure of networks.",
        "date": DateTime(2025, 2, 20),
        "location": "Main Auditorium",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 100,
      },
      {
        "id": "evt_career_fair",
        "title": "Career Fair",
        "description": "Meet representatives from top companies and explore internship and job opportunities.",
        "date": DateTime(2025, 3, 15),
        "location": "Career Center",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 150,
      },
      {
        "id": "evt_end_of_year_carnival",
        "title": "End of Year Carnival",
        "description": "A fun-filled carnival with games, music, and food stalls to celebrate the end of the academic year.",
        "date": DateTime(2025, 5, 30),
        "location": "Campus Green",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 200,
      },
      {
        "id": "evt_startup_4_0",
        "title": "Startup 4.0: Pitch Your Tech Idea",
        "description": "Competition to pitch your tech startup idea to a panel of judges and potential investors.",
        "date": DateTime(2025, 4, 10),
        "location": "Innovation Hub",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 80,
      },
      {
        "id": "evt_study_skills_seminar",
        "title": "Effective Study Skills Seminar",
        "description": "Learn proven techniques to enhance your study habits and academic performance.",
        "date": DateTime(2025, 2, 28),
        "location": "Library Conference Room",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 120,
      },
      {
        "id": "evt_matriculation",
        "title": "Matriculation",
        "description": "Official ceremony to matriculate new students into the university.",
        "date": DateTime(2025, 1, 10),
        "location": "Main Auditorium",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 300,
      },
      {
        "id": "evt_convocation",
        "title": "Convocation",
        "description": "Graduation ceremony to confer degrees on graduating students.",
        "date": DateTime(2025, 12, 12),
        "location": "Main Auditorium",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 300,
      },
      {
        "id": "evt_club_fair",
        "title": "Club Fair",
        "description": "Showcase of student clubs and societies; sign up for the ones that interest you.",
        "date": DateTime(2025, 3, 1),
        "location": "Student Union Hall",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 250,
      },
      {
        "id": "evt_business_summit",
        "title": "Business Summit Trade Fair",
        "description": "Join industry leaders and entrepreneurs at our annual business summit and trade fair.",
        "date": DateTime(2025, 4, 20),
        "location": "Student Union Hall",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 180,
      },
      {
        "id": "evt_final_year_picnic",
        "title": "Final Year Picnic",
        "description": "A relaxed outdoor picnic to celebrate the final year cohort.",
        "date": DateTime(2025, 5, 5),
        "location": "Lakeside Park",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 100,
      },
      {
        "id": "evt_cv_writing_seminar",
        "title": "CV Writing Seminar",
        "description": "Practical workshop on crafting a standout CV for job and internship applications.",
        "date": DateTime(2025, 3, 22),
        "location": "Career Center Workshop Room",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 80,
      },
      {
        "id": "evt_graduate_with_good_grade",
        "title": "Seminar: Tips on How to Graduate with a Good Grade",
        "description": "Expert advice on study strategies, time management, and exam preparation.",
        "date": DateTime(2025, 4, 5),
        "location": "Lecture Theatre 2",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 120,
      },
      {
        "id": "evt_law_dinner",
        "title": "Law Dinner",
        "description": "Formal dinner hosted by the Law Student Society for networking and celebration.",
        "date": DateTime(2025, 3, 29),
        "location": "Law Faculty Hall",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 60,
      },
      {
        "id": "evt_charity_food_fair",
        "title": "Charity Fundraising Food Fair",
        "description": "Hostel community event to raise funds through food stalls and bake sales.",
        "date": DateTime(2025, 4, 15),
        "location": "Hostel Dining Hall",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 150,
      },
      {
        "id": "evt_grant_writing_workshop",
        "title": "Workshop: Writing The Winning Grant",
        "description": "Hands-on workshop on crafting successful grant proposals.",
        "date": DateTime(2025, 2, 18),
        "location": "Economics Building Seminar Room",
        "imageURL": "",
        "organizer": "",
        "attendees": <String>[],
        "comments": <CommentModel>[],
        "averageRating": 0.0,
        "totalSpots": 70,
      },
    ];

    try {
      for (var event in events) {
        await firestore.collection('events').doc(event['id']).set(event);
      }
      print('Event data initialized successfully.');
    } catch (e) {
      print('Error initializing event data: $e');
    }
  }
  static List<Map<String, dynamic>> _generateComments() {
    return [
      {
        "userId": "o34HTalfs9czo5CG3g8vD1v32pf2",
        "text": "Amazing insights, really enjoyed the talk!",
        "rating": 5.0,
        "timestamp": DateTime(2024, 3, 10).toIso8601String(),
        "replies": [
          {
            "userId": "361YU6NGGbWKjv44qX0ZqIgteCZ2",
            "text": "Thank you for attending!",
            "timestamp": DateTime(2024, 3, 11).toIso8601String()
          }
        ]
      },
      {
        "userId": "yZJYCBcRIHhfgff409oBdh4tVxz1",
        "text": "Could have been more interactive, but still good.",
        "rating": 4.0,
        "timestamp": DateTime(2024, 2, 18).toIso8601String(),
        "replies": []
      }
    ];
  }

  static List<Map<String, dynamic>> _generateNotifications() {
    return [
      {
        "id": "notif001",
        "title": "Event Reminder",
        "message": "Your RSVP for 'Tech Expo' is confirmed!",
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false
      }
    ];
  }
}
