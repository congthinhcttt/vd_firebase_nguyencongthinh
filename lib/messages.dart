import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'message_bubble.dart';

class Messages extends StatelessWidget {
  const Messages({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chat')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (ctx, chatSnapshot) {
        if (chatSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final chatDocs = chatSnapshot.data!.docs;
        return ListView.builder(
          reverse: true,
          itemCount: chatDocs.length,
          itemBuilder: (ctx, index) {
            final doc = chatDocs[index];
            final data = doc.data() as Map<String, dynamic>;
            final text = data['text'] as String? ?? '';
            final userId = data['userId'] as String? ?? 'unknown';
            final ts = data['createdAt'] as Timestamp?;
            final date = ts != null ? ts.toDate() : DateTime.now();
            final currentUid = FirebaseAuth.instance.currentUser?.uid;
            return MessageBubble(
              text,
              userId == currentUid,
              userId,
              date,
            );
          },
        );
      },
    );
  }
}
