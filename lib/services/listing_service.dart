import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/listing_model.dart';
import '../models/review_model.dart';

class ListingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Get real-time stream of all listings from Firestore
  Stream<List<ListingModel>> getListingsStream() {
    return _firestore.collection('listings').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        try {
          return ListingModel.fromMap(doc.data(), doc.id);
        } catch (e) {
          print('Error parsing listing ${doc.id}: $e');
          return null;
        }
      }).whereType<ListingModel>().toList();
    });
  }

  /// Upload dynamic property images to Firebase Storage and retrieve the download URL
  Future<String> uploadImage(Uint8List imageBytes, String fileName) async {
    try {
      final Reference ref = _storage.ref().child('listings/$fileName');
      final UploadTask uploadTask = ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }

  /// Save a new listing directly in Firestore
  Future<void> addListing(ListingModel listing) async {
    try {
      await _firestore.collection('listings').doc(listing.id).set(listing.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Save modifications to a listing in Firestore
  Future<void> updateListing(ListingModel listing) async {
    try {
      await _firestore.collection('listings').doc(listing.id).update(listing.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a listing permanently from Firestore
  Future<void> deleteListing(String listingId) async {
    try {
      await _firestore.collection('listings').doc(listingId).delete();
    } catch (e) {
      rethrow;
    }
  }

  /// Add review and safely recalculate total listing score inside a Firestore Transaction
  Future<void> addReview(String listingId, ReviewModel review) async {
    final DocumentReference docRef = _firestore.collection('listings').doc(listingId);

    try {
      // 1. Store the review in the dedicated top-level 'reviews' collection in the database
      final reviewId = 'rev_${listingId}_${DateTime.now().millisecondsSinceEpoch}';
      final Map<String, dynamic> reviewData = review.toMap();
      reviewData['id'] = reviewId;
      reviewData['listingId'] = listingId;
      reviewData['createdAt'] = FieldValue.serverTimestamp();
      
      try {
        await _firestore.collection('reviews').doc(reviewId).set(reviewData);
      } catch (e) {
        print('Warning: Failed to save review to top-level collection (likely rules permission). Continuing with transaction: $e');
      }

      // 2. Perform the listing document transaction update
      await _firestore.runTransaction((transaction) async {
        final DocumentSnapshot docSnapshot = await transaction.get(docRef);
        if (!docSnapshot.exists) {
          throw Exception("Listing does not exist!");
        }

        final Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        final ListingModel listing = ListingModel.fromMap(data, docSnapshot.id);
        
        final List<ReviewModel> updatedReviews = List.from(listing.reviews)..add(review);
        
        double totalRating = 0.0;
        for (var r in updatedReviews) {
          totalRating += r.rating;
        }
        final newRating = double.parse((totalRating / updatedReviews.length).toStringAsFixed(1));

        transaction.update(docRef, {
          'reviews': updatedReviews.map((r) => r.toMap()).toList(),
          'reviewsCount': updatedReviews.length,
          'rating': newRating,
        });
      });
    } catch (e) {
      rethrow;
    }
  }
}
