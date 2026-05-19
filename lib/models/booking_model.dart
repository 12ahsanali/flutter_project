class BookingModel {
  final String id;
  final String userId;
  final String listingId;
  final String listingTitle;
  final String listingImage;
  final String userName;
  final String dates;
  final String phone;
  final String message;
  final String status; // 'pending', 'accepted', 'rejected', 'completed'
  final double price;

  BookingModel({
    required this.id,
    required this.userId,
    required this.listingId,
    required this.listingTitle,
    required this.listingImage,
    required this.userName,
    required this.dates,
    required this.phone,
    required this.message,
    required this.status,
    required this.price,
  });

  BookingModel copyWith({
    String? id,
    String? userId,
    String? listingId,
    String? listingTitle,
    String? listingImage,
    String? userName,
    String? dates,
    String? phone,
    String? message,
    String? status,
    double? price,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      listingId: listingId ?? this.listingId,
      listingTitle: listingTitle ?? this.listingTitle,
      listingImage: listingImage ?? this.listingImage,
      userName: userName ?? this.userName,
      dates: dates ?? this.dates,
      phone: phone ?? this.phone,
      message: message ?? this.message,
      status: status ?? this.status,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'listingImage': listingImage,
      'userName': userName,
      'dates': dates,
      'phone': phone,
      'message': message,
      'status': status,
      'price': price,
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BookingModel(
      id: documentId,
      userId: map['userId'] ?? '',
      listingId: map['listingId'] ?? '',
      listingTitle: map['listingTitle'] ?? '',
      listingImage: map['listingImage'] ?? '',
      userName: map['userName'] ?? '',
      dates: map['dates'] ?? '',
      phone: map['phone'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'pending',
      price: (map['price'] ?? 0.0).toDouble(),
    );
  }
}
