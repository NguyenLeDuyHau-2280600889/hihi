class TourTemplate {
  final String id;
  final String name;
  final List<String> imageUrls;
  final double averageRating;
  final int totalReviews;
  final int totalTrips;

  TourTemplate({
    required this.id,
    required this.name,
    required this.imageUrls,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.totalTrips = 0,
  });
}
