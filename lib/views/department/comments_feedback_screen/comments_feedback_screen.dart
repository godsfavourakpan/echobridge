import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../controllers/comments/comments_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/comment_model.dart';
import '../../../models/event_model.dart';
import '../../student/feedback/feedback_screen.dart';
import '../navigation_drawer.dart';
import 'package:get/get.dart';

class CommentsFeedbackScreen extends StatelessWidget {
  final CommentsController commentsController = Get.put(CommentsController());

  CommentsFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: const Text(
          "Comments & Feedback",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      drawer: CustomNavigationDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Event Selection Dropdown
            Obx(() {
              if (commentsController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (commentsController.events.isEmpty) {
                return const Center(child: Text("No events available"));
              }

              return DropdownButtonFormField<EventModel>(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey,
                  hintText: "Select an event",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: commentsController.events
                    .map((event) => DropdownMenuItem(
                  value: event,
                  child: Text(event.title),
                ))
                    .toList(),
                onChanged: (EventModel? event) {
                  if (event != null) {
                    commentsController.selectedEvent.value = event;
                    commentsController.fetchComments(event.id);
                  }
                },
              );
            }),
            const SizedBox(height: 20),

            /// Search Bar
            TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey,
                hintText: "Search comments...",
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (query) => commentsController.searchQuery.value = query,
            ),
            const SizedBox(height: 16),

            /// Comments List
            Expanded(
              child: Obx(() {
                if (commentsController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (commentsController.comments.isEmpty) {
                  return const Center(child: Text("No comments found"));
                }

                final filteredComments = commentsController.comments.where((comment) {
                  final query = commentsController.searchQuery.value.toLowerCase();
                  return comment.text.toLowerCase().contains(query);
                }).toList();

                return ListView.builder(
                  itemCount: filteredComments.length,
                  itemBuilder: (context, index) {
                    final comment = filteredComments[index];
                    return _buildCommentCard(comment);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Comment Card UI
  Widget _buildCommentCard(CommentModel comment) {
    return GestureDetector(
      onTap: () {
        try {
          // ✅ Get the currently selected event
          EventModel? event = commentsController.selectedEvent.value;

          if (event != null) {
            // Navigate to FeedbackScreen with the found event
            Get.to(() => FeedbackScreen(event: event));
          } else {
            Get.snackbar("Error", "No event selected for this comment!");
          }
        } catch (e) {
          Get.snackbar("Error", "Failed to fetch event: $e");
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.eventCardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  comment.userName ?? comment.userId, // fallback if name not yet loaded
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: List.generate(
                    5,
                        (index) => Icon(
                      Icons.star,
                      color: index < comment.rating ? Colors.amber : Colors.white24,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment.text,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Posted on: ${DateFormat('yyyy-MM-dd').format(comment.timestamp)}",
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => commentsController.deleteComment(
                    commentsController.selectedEvent.value!.id,
                    comment,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}