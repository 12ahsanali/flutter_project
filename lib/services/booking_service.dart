import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Submit a new booking order request to Firestore
  Future<void> createBooking(BookingModel booking) async {
    try {
      await _firestore.collection('requests').doc(booking.id).set(booking.toMap());
    } catch (e) {
      rethrow;
    }
  }

  /// Stream of bookings placed by a specific user (My Orders)
  Stream<List<BookingModel>> getBookingsForUserStream(String userId) {
    return _firestore
        .collection('requests')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BookingModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Stream of booking requests received for an owner's properties (Owner Requests)
  Stream<List<BookingModel>> getBookingsForOwnerStream(List<String> ownerListingIds) {
    if (ownerListingIds.isEmpty) {
      return Stream.value([]);
    }
    
    // Firestore whereIn supports up to 30 items per query
    final chunks = <List<String>>[];
    for (var i = 0; i < ownerListingIds.length; i += 10) {
      chunks.add(
        ownerListingIds.sublist(
          i,
          i + 10 > ownerListingIds.length ? ownerListingIds.length : i + 10,
        ),
      );
    }

    // For simplicity and efficiency, we return the stream for the first chunk or standard whereIn.
    // If the list is large, we can queries the active ones.
    final queryList = ownerListingIds.length > 30 
        ? ownerListingIds.sublist(0, 30) 
        : ownerListingIds;

    return _firestore
        .collection('requests')
        .where('listingId', whereIn: queryList)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BookingModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Update booking state (pending, accepted, rejected, completed) in Firestore
  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    try {
      await _firestore.collection('requests').doc(bookingId).update({
        'status': newStatus,
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a booking request from Firestore
  Future<void> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('requests').doc(bookingId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
