enum LocationType {
  homeVisit('Home Visit'),
  studio('Studio'),
  online('Online');

  const LocationType(this.label);

  final String label;
}

class Teacher {
  const Teacher({
    required this.name,
    required this.initials,
    required this.subject,
    required this.locationType,
    required this.distanceLabel,
    required this.pricePerSession,
    required this.rating,
    required this.reviewCount,
    this.verified = true,
  });

  final String name;
  final String initials;
  final String subject;
  final LocationType locationType;
  final String distanceLabel;
  final int pricePerSession;
  final double rating;
  final int reviewCount;
  final bool verified;

  String get priceLabel {
    final thousands = (pricePerSession / 1000).round();
    return 'Rp$thousands.000 / session';
  }
}
