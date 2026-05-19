// LuxeHaven Unit Tests
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project/providers/listings_provider.dart';

void main() {
  group('ListingsProvider Unit Tests', () {
    test('Initial listings count should be 5', () {
      final provider = ListingsProvider();
      expect(provider.allListings.length, 5);
    });

    test('Filter category and search queries update state', () {
      final provider = ListingsProvider();
      
      provider.selectCategory('Villas');
      expect(provider.selectedCategory, 'Villas');
      
      provider.updateSearchQuery('Lakeside');
      expect(provider.searchQuery, 'Lakeside');
    });
  });
}
