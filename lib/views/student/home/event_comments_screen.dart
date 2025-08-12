import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EventCommentsScreen extends StatelessWidget {
  const EventCommentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D19),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.left_chevron,
                size: 28, color: Colors.white),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halloween Party',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 10),
                _buildMessage(
                    "Welcome to the discussion group for the halloween party.\nPlease remember to remain respectful to other people.\nEnjoy the event!🤗",
                    false),
                _buildMessage("Yoooo, the party is rad", true),
                _buildMessage("Who has tried the slush?", false),
                _buildMessage(
                    "That has to be some of the best slush ever", false),
                _buildMessage("Where is it?", true),
                _buildMessage("Near the food court", false),
                _buildMessage("Thanks", true),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('👍', style: TextStyle(fontSize: 150)),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Icon(Icons.attach_file,
                      color: Colors.white.withOpacity(0.8), size: 28),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Message...',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.send, color: Colors.blueAccent, size: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isSentByMe) {
    return Align(
      alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(14),
        margin:
            EdgeInsets.symmetric(vertical: 5, horizontal: isSentByMe ? 30 : 30),
        decoration: BoxDecoration(
          gradient: isSentByMe
              ? const LinearGradient(
                  colors: [Color(0xFF7B61FF), Color(0xFF512DA8)])
              : const LinearGradient(
                  colors: [Color(0xFF222244), Color(0xFF1A1A33)]),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isSentByMe ? 15 : 0),
            topRight: Radius.circular(isSentByMe ? 0 : 15),
            bottomLeft: const Radius.circular(15),
            bottomRight: const Radius.circular(15),
          ),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
