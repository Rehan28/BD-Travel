import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/review_model.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository();
});

class ReviewsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'reviews';

  Stream<List<Review>> getReviewsByItem(String itemId) {
    return _firestore
        .collection(_collection)
        .where('itemId', isEqualTo: itemId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Review.fromFirestore(doc))
            .toList());
  }

  Future<void> addReview(Review review) async {
    await _firestore.collection(_collection).add(review.toFirestore());
  }

  Future<void> deleteReview(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}

final reviewsByItemProvider = 
    StreamProvider.family<List<Review>, String>((ref, itemId) {
  final repository = ref.watch(reviewsRepositoryProvider);
  return repository.getReviewsByItem(itemId);
});
