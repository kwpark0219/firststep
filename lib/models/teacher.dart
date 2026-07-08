import 'review.dart';

enum LocationType {
  homeVisit('Home Visit', 'home_visit'),
  studio('Studio', 'studio'),
  online('Online', 'online');

  const LocationType(this.label, this.dbValue);

  final String label;
  final String dbValue;

  static LocationType fromDb(String value) {
    return LocationType.values.firstWhere((type) => type.dbValue == value);
  }
}

class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    required this.initials,
    required this.subject,
    required this.locationType,
    required this.distanceLabel,
    required this.pricePerSession,
    required this.rating,
    required this.reviewCount,
    required this.ageRange,
    required this.bio,
    required this.reviews,
    this.verified = true,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    final reviewsJson = json['reviews'] as List<dynamic>? ?? const [];
    return Teacher(
      id: json['id'] as String,
      name: json['name'] as String,
      initials: json['initials'] as String,
      subject: json['subject'] as String,
      locationType: LocationType.fromDb(json['location_type'] as String),
      distanceLabel: json['distance_label'] as String? ?? 'Nearby',
      pricePerSession: json['price_per_session'] as int,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['review_count'] as int,
      ageRange: json['age_range'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      verified: json['verified'] as bool? ?? true,
      reviews: reviewsJson
          .map((r) => Review.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String name;
  final String initials;
  final String subject;
  final LocationType locationType;
  final String distanceLabel;
  final int pricePerSession;
  final double rating;
  final int reviewCount;
  final String ageRange;
  final String bio;
  final List<Review> reviews;
  final bool verified;

  String get priceLabel {
    final thousands = (pricePerSession / 1000).round();
    return 'Rp$thousands.000 / session';
  }
}
