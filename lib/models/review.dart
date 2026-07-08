class Review {
  const Review({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.timeLabel,
  });

  final String reviewerName;
  final double rating;
  final String comment;
  final String timeLabel;
}
