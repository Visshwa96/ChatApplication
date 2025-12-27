import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String senderId;
  final String senderEmail;
  final String receiverId;
  final String content;
  final Timestamp timestamp;

  final bool isRead;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.senderEmail,
    this.isRead = false,
  });
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "senderId": senderId,
      "senderEmail": senderEmail,
      "receiverId": receiverId,
      "content": content,
      "timestamp": timestamp,
      "isRead": isRead,
    };
  }
}
