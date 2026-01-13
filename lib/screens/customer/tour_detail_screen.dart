import 'package:flutter/material.dart';
import '../../models/tour.dart';
import '../../models/booking.dart';
import '../../database/booking_repository.dart';
import '../../database/tour_repository.dart';
import '../../services/auth_service.dart';
import '../../widgets/seat_selection_dialog.dart';
import 'widgets/tour_detail_widgets.dart';

class TourDetailScreen extends StatefulWidget {
  final Tour tour;
  
  const TourDetailScreen({super.key, required this.tour});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  final BookingRepository _bookingRepository = BookingRepository();
  final TourRepository _tourRepository = TourRepository();
  int _selectedImageIndex = 0;

  void _handleImageSelected(int index) {
    setState(() => _selectedImageIndex = index);
  }

  Future<void> _handleBookingFlow() async {
    final numberOfTickets = await showDialog<int>(
      context: context,
      builder: (context) => NumberOfTicketsDialog(maxTickets: widget.tour.availableSlots),
    );

    if (numberOfTickets == null || numberOfTickets <= 0) return;
    if (!mounted) return;

    await _showBookingInfoDialog(numberOfTickets);
  }

  Future<void> _showBookingInfoDialog(int numberOfTickets) async {
    final nameController = TextEditingController(text: AuthService.currentUser?.name ?? '');
    final phoneController = TextEditingController();
    List<int> selectedSeats = [];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => BookingInfoDialog(
          nameController: nameController,
          phoneController: phoneController,
          numberOfTickets: numberOfTickets,
          selectedSeats: selectedSeats,
          ticketPrice: widget.tour.price,
          onSelectSeats: () => _handleSeatSelection(numberOfTickets, (seats) {
            setState(() => selectedSeats = seats);
          }),
          onConfirm: () => _handleConfirmBooking(
            dialogContext,
            nameController,
            phoneController,
            numberOfTickets,
            selectedSeats,
          ),
          onCancel: () => Navigator.pop(dialogContext),
        ),
      ),
    );
  }

  Future<void> _handleSeatSelection(int numberOfTickets, Function(List<int>) onSeatsSelected) async {
    final bookedSeats = await _bookingRepository.getBookedSeatsForTour(widget.tour.id);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (seatDialogContext) => SeatSelectionDialog(
        totalSeats: widget.tour.totalSeats,
        bookedSeats: bookedSeats,
        numberOfPeople: numberOfTickets,
        onSeatsSelected: onSeatsSelected,
      ),
    );
  }

  Future<void> _handleConfirmBooking(
    BuildContext dialogContext,
    TextEditingController nameController,
    TextEditingController phoneController,
    int numberOfTickets,
    List<int> selectedSeats,
  ) async {
    if (nameController.text.isEmpty) {
      _showError('Vui lòng nhập họ tên!');
      return;
    }

    if (phoneController.text.isEmpty) {
      _showError('Vui lòng nhập số điện thoại!');
      return;
    }

    final user = AuthService.currentUser;
    if (user == null) {
      _showError('Vui lòng đăng nhập!');
      return;
    }

    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      bookingCode: Booking.generateBookingCode(),
      userId: user.id,
      tourId: widget.tour.id,
      bookingDate: DateTime.now(),
      status: BookingStatus.pending,
      numberOfPeople: numberOfTickets,
      customerName: nameController.text,
      customerPhone: phoneController.text,
      seatNumbers: selectedSeats,
    );

    await _bookingRepository.insertBooking(booking);

    final updatedTour = Tour(
      id: widget.tour.id,
      templateId: widget.tour.templateId,
      name: widget.tour.name,
      description: widget.tour.description,
      departure: widget.tour.departure,
      destination: widget.tour.destination,
      accommodation: widget.tour.accommodation,
      startDate: widget.tour.startDate,
      endDate: widget.tour.endDate,
      price: widget.tour.price,
      availableSlots: widget.tour.availableSlots - numberOfTickets,
      totalSeats: widget.tour.totalSeats,
      imageUrls: widget.tour.imageUrls,
    );
    await _tourRepository.updateTour(updatedTour);

    if (!dialogContext.mounted) return;
    Navigator.pop(dialogContext);
    Navigator.pop(context);

    _showSuccess('Đặt vé thành công! Mã vé: ${booking.bookingCode}');
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TourDetailBody(
      tour: widget.tour,
      selectedImageIndex: _selectedImageIndex,
      onImageSelected: _handleImageSelected,
      onBookNow: _handleBookingFlow,
    );
  }
}
