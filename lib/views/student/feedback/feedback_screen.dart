import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:echobridge/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/event/event_controller.dart';
import '../../../core/utils/app_images.dart';
import '../../../models/comment_model.dart';
import '../../../models/event_model.dart';

class FeedbackScreen extends StatelessWidget {
  final EventModel event;
  final EventController eventController = Get.find<EventController>();

  FeedbackScreen({required this.event, super.key});

  @override
  Widget build(BuildContext context) {
    eventController.fetchEventDetails(event.id);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Unfocus the keyboard
        EventController.to.clearReplyFields(); // We'll define this below
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text(
            "Event Feedback",
            style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Obx(() {
            final updatedEvent = eventController.events.firstWhereOrNull((e) => e.id == event.id) ?? event;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    updatedEvent.imageURL,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  updatedEvent.title,
                  style: const TextStyle(color: AppColors.feedbackPrimary, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: updatedEvent.comments.length,
                    itemBuilder: (context, index) {
                      final comment = updatedEvent.comments[index];
                      return _buildCommentWithReplies(comment, updatedEvent);
                    },
                  ),
                ),
                _buildCommentInput(updatedEvent),
              ],
            );
          }),
        ),
      ),
    );
  }

  /// Builds a comment along with its replies and reply input
  Widget _buildCommentWithReplies(CommentModel comment, EventModel event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildComment(comment),
        if (comment.replies.isNotEmpty) _buildReplies(comment.replies),
        _buildReplyInput(event, comment),
      ],
    );
  }

  /// Builds a single comment
  Widget _buildComment(CommentModel comment) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(comment.userId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: CircularProgressIndicator());
        }

        final userData = snapshot.data!;
        String userName = "${userData['firstName']} ${userData['lastName']}";
        String userProfilePic = userData['photoURL'];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: userProfilePic.isNotEmpty
                    ? NetworkImage(userProfilePic)
                    : const AssetImage(AppImages.profile) as ImageProvider,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(color: AppColors.feedbackPrimary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                        5,
                            (index) => Icon(
                          Icons.star,
                          color: index < comment.rating ? Colors.amber : Colors.black38,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.text,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds the list of replies
  Widget _buildReplies(List<ReplyModel> replies) {
    return Padding(
      padding: const EdgeInsets.only(left: 40),
      child: Column(
        children: replies.map((reply) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(reply.userId).get(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const SizedBox.shrink();
              }

              final user = snapshot.data!;
              final fullName = "${user['firstName']} ${user['lastName']}";

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  ListTile(
                    leading: const Icon(Icons.reply, color: Colors.black38, size: 18),
                    title: Text(reply.text, style: const TextStyle(color: Colors.black54)),
                  ),
                ],
              );
            },
          );
        }).toList(),
      ),
    );
  }

  /// Reply input field
  Widget _buildReplyInput(EventModel event, CommentModel comment) {
    final TextEditingController replyController = TextEditingController();
    final RxBool showTextField = false.obs;

    return Obx(() => Padding(
      padding: const EdgeInsets.only(left: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!showTextField.value)
            GestureDetector(
              onTap: () => showTextField.value = true,
              child: Text(
                "Reply",
                style: TextStyle(color: Colors.blueAccent, fontStyle: FontStyle.italic),
              ),
            ),
          if (showTextField.value)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: replyController,
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      hintText: "Write a reply...",
                      hintStyle: const TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () async {
                    if (replyController.text.trim().isNotEmpty) {
                      await eventController.addReply(event.id, comment, replyController.text.trim());
                      replyController.clear();
                      showTextField.value = false; // Hide the field again
                    }
                  },
                ),
              ],
            ),
        ],
      ),
    ));
  }

  /// Comment input field
  Widget _buildCommentInput(EventModel updatedEvent) {
    final TextEditingController commentController = TextEditingController();
    final RxInt selectedRating = 3.obs;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.feedbackPrimary.withOpacity(0.26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const Text(
          //   "Leave a comment",
          //   style: TextStyle(color: Colors.black26, fontSize: 16, fontWeight: FontWeight.bold),
          // ),
          TextField(
            controller: commentController,
            style: const TextStyle(color: Colors.black87),
            maxLines: 1,
            decoration: InputDecoration(
              hintText: "Leave a comment",
              hintStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w700),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
            ),
          ),
          Obx(() => Row(
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  Icons.star,
                  color: index < selectedRating.value ? Colors.amber : Colors.black26,
                ),
                onPressed: () => selectedRating.value = index + 1,
              );
            }),
          )),
          ElevatedButton(
            onPressed: () async {
              final commentText = commentController.text.trim();
              if (commentText.isNotEmpty) {
                await eventController.addComment(updatedEvent.id, commentText, selectedRating.value.toDouble());
                commentController.clear();
                selectedRating.value = 3;
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Center(
              child: Text(
                "Submit Feedback",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }
}
