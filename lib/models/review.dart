import '../utils/date_labels.dart';

class Review {
  const Review({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      reviewerName: json['reviewer_name'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  String get timeLabel => formatRelativeTime(createdAt);
}
