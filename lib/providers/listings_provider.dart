import 'package:flutter/material.dart';
import '../models/listing_model.dart';
import '../models/review_model.dart';
import '../services/listing_service.dart';

class ListingsProvider extends ChangeNotifier {
  final ListingService _listingService = ListingService();
  List<ListingModel> _listings = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<ListingModel> get allListings => List.unmodifiable(_listings);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  ListingsProvider() {
    _initListings();
  }

  void _initListings() {
    _listingService.getListingsStream().listen((listingsList) {
      _listings = listingsList;
      _isLoading = false;
      notifyListeners();
    });
  }

  // Filter listings by search query and category
  List<ListingModel> get filteredListings {
    return _listings.where((listing) {
      final matchesSearch = listing.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          listing.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          listing.country.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == 'All' || 
          listing.category.toLowerCase() == _selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Get listings owned by a specific host
  List<ListingModel> getListingsByOwner(String ownerId) {
    return _listings.where((listing) => listing.ownerId == ownerId).toList();
  }

  // Get categories present in the listings
  List<String> get categories {
    final set = {'All'};
    for (var l in _listings) {
      set.add(l.category);
    }
    return set.toList();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> addListing(ListingModel listing) async {
    await _listingService.addListing(listing);
  }

  Future<void> addReview(String listingId, ReviewModel review) async {
    await _listingService.addReview(listingId, review);
  }

  Future<void> updateListing(ListingModel updatedListing) async {
    await _listingService.updateListing(updatedListing);
  }

  Future<void> deleteListing(String id) async {
    await _listingService.deleteListing(id);
  }

  ListingModel? findById(String id) {
    try {
      return _listings.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }
}
