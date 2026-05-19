import 'dart:async';
import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingsProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();
  
  List<BookingModel> _userBookings = [];
  List<BookingModel> _ownerRequests = [];
  
  StreamSubscription<List<BookingModel>>? _userSubscription;
  StreamSubscription<List<BookingModel>>? _ownerSubscription;

  List<BookingModel> get bookings => List.unmodifiable([..._userBookings, ..._ownerRequests]);
  List<BookingModel> get ownerRequests => List.unmodifiable(_ownerRequests);

  String _activeUserId = '';
  List<String> _activeOwnerListingIds = [];

  // Retrieve user bookings filtered by user ID
  List<BookingModel> getBookingsForUser(String userId) {
    return _userBookings;
  }

  /// Subscribe to a customer's bookings in real-time
  void listenToUserBookings(String userId) {
    if (_activeUserId == userId) return;
    _activeUserId = userId;
    _userSubscription?.cancel();
    _userSubscription = _bookingService.getBookingsForUserStream(userId).listen((bookingsList) {
      _userBookings = bookingsList;
      notifyListeners();
    });
  }

  /// Subscribe to booking requests for listings owned by the active host
  void listenToOwnerRequests(List<String> ownerListingIds) {
    final set1 = Set.from(_activeOwnerListingIds);
    final set2 = Set.from(ownerListingIds);
    if (set1.length == set2.length && set1.containsAll(set2)) {
      return;
    }
    _activeOwnerListingIds = List.from(ownerListingIds);
    _ownerSubscription?.cancel();
    _ownerSubscription = _bookingService.getBookingsForOwnerStream(ownerListingIds).listen((requestsList) {
      _ownerRequests = requestsList;
      notifyListeners();
    });
  }

  /// Cancel all active stream subscriptions on logout
  void clearSubscriptions() {
    _userSubscription?.cancel();
    _userSubscription = null;
    _ownerSubscription?.cancel();
    _ownerSubscription = null;
    _userBookings.clear();
    _ownerRequests.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    _ownerSubscription?.cancel();
    super.dispose();
  }

  Future<void> createBooking(BookingModel booking) async {
    await _bookingService.createBooking(booking);
  }

  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    await _bookingService.updateBookingStatus(bookingId, newStatus);
  }

  Future<void> deleteBooking(String bookingId) async {
    await _bookingService.deleteBooking(bookingId);
  }
}
