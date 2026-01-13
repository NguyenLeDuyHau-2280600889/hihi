class Review {
  final String id;
  final String userId;
  final String tourId;
  final String? bookingId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.tourId,
    this.bookingId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String,
      userId: map['userId'] ?? map['customer_id'] as String,
      tourId: map['tourId'] ?? map['tour_id'] as String,
      bookingId: map['bookingId'] ?? map['booking_id'] as String?,
      rating: map['rating'] as int,
      comment: map['comment'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'tourId': tourId,
      'bookingId': bookingId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
