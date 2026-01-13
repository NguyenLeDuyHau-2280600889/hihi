enum BookingStatus { pending, confirmed, cancelled, completed }

class Booking {
  final String id;
  final String bookingCode;
  final String userId;
  final String tourId;
  final DateTime bookingDate;
  final BookingStatus status;
  final int numberOfPeople;
  final String customerName;
  final String customerPhone;
  final List<int> seatNumbers;

  Booking({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.tourId,
    required this.bookingDate,
    required this.status,
    required this.numberOfPeople,
    required this.customerName,
    required this.customerPhone,
    required this.seatNumbers,
  });

  static String generateBookingCode() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final letters = String.fromCharCodes([
      65 + (random % 26),
      65 + ((random ~/ 26) % 26),
      65 + ((random ~/ 676) % 26),
    ]);
    final numbers = ((random % 900) + 100).toString();
    return '$letters$numbers';
  }
}
