import 'review_model.dart';

class ListingModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final String country;
  final double rating;
  final int reviewsCount;
  final List<ReviewModel> reviews;
  final double latitude;
  final double longitude;
  final String address;
  final List<String> amenities;
  final String ownerId; // Owner separation field

  ListingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.country,
    required this.rating,
    required this.reviewsCount,
    required this.reviews,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.amenities,
    required this.ownerId,
  });

  ListingModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    String? country,
    double? rating,
    int? reviewsCount,
    List<ReviewModel>? reviews,
    double? latitude,
    double? longitude,
    String? address,
    List<String>? amenities,
    String? ownerId,
  }) {
    return ListingModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      country: country ?? this.country,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      reviews: reviews ?? this.reviews,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      amenities: amenities ?? this.amenities,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'country': country,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'reviews': reviews.map((r) => r.toMap()).toList(),
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'amenities': amenities,
      'ownerId': ownerId,
    };
  }

  factory ListingModel.fromMap(Map<String, dynamic> map, String documentId) {
    var rawReviews = map['reviews'] as List<dynamic>? ?? [];
    List<ReviewModel> parsedReviews = rawReviews
        .map((r) => ReviewModel.fromMap(Map<String, dynamic>.from(r)))
        .toList();

    return ListingModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      country: map['country'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewsCount: map['reviewsCount'] ?? 0,
      reviews: parsedReviews,
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      address: map['address'] ?? '',
      amenities: List<String>.from(map['amenities'] ?? []),
      ownerId: map['ownerId'] ?? '',
    );
  }
}
