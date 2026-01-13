class Tour {
  final String id;
  final String templateId;
  final String name;
  final String description;
  final String departure;
  final String destination;
  final String accommodation;
  final DateTime startDate;
  final DateTime endDate;
  final double price;
  final int availableSlots;
  final int totalSeats;
  final List<String> imageUrls;
  final double averageRating;
  final int totalReviews;

  Tour({
    required this.id,
    required this.templateId,
    required this.name,
    required this.description,
    required this.departure,
    required this.destination,
    required this.accommodation,
    required this.startDate,
    required this.endDate,
    required this.price,
    required this.availableSlots,
    required this.totalSeats,
    required this.imageUrls,
    this.averageRating = 0.0,
    this.totalReviews = 0,
  });
}
