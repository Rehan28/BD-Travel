import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String userId;
  final String userName;
  final String itemId;
  final String itemType;
  final double rating;
  final String title;
  final String comment;
  final DateTime createdAt;
  final List<String> imageUrls;

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.itemId,
    required this.itemType,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
    required this.imageUrls,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      itemId: data['itemId'] ?? '',
      itemType: data['itemType'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      title: data['title'] ?? '',
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'itemId': itemId,
      'itemType': itemType,
      'rating': rating,
      'title': title,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'imageUrls': imageUrls,
    };
  }
}
