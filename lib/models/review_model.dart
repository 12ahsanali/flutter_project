class ReviewModel {
  final String userName;
  final String userImage;
  final double rating;
  final String comment;
  final String date;

  ReviewModel({
    required this.userName,
    required this.userImage,
    required this.rating,
    required this.comment,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'userName': userName,
      'userImage': userImage,
      'rating': rating,
      'comment': comment,
      'date': date,
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      userName: map['userName'] ?? '',
      userImage: map['userImage'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      comment: map['comment'] ?? '',
      date: map['date'] ?? '',
    );
  }
}
