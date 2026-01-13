import 'package:flutter/material.dart';
import '../../models/booking.dart';
import '../../models/tour.dart';
import '../../models/review.dart';
import '../../database/booking_repository.dart';
import '../../database/tour_repository.dart';
import '../../database/review_repository.dart';
import '../../services/auth_service.dart';
import 'widgets/booking_history_widgets.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> with SingleTickerProviderStateMixin {
  final BookingRepository _bookingRepository = BookingRepository();
  final TourRepository _tourRepository = TourRepository();
  final ReviewRepository _reviewRepository = ReviewRepository();
  List<Map<String, dynamic>> _bookingsWithTours = [];
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    
    // Cập nhật trạng thái completed cho các booking đã kết thúc
    await _bookingRepository.updateCompletedBookings();
    
    final user = AuthService.currentUser;
    if (user != null) {
      final bookings = await _bookingRepository.getBookingsByUserId(user.id);
      _bookingsWithTours = [];
      
      for (var booking in bookings) {
        final tour = await _tourRepository.getTourById(booking.tourId);
        final review = await _reviewRepository.getReviewByBookingId(booking.id);
        if (tour != null) {
          _bookingsWithTours.add({
            'booking': booking,
            'tour': tour,
            'review': review,
          });
        }
      }
    }
    
    setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> _getFilteredBookings(BookingStatus? status) {
    if (status == null) return _bookingsWithTours;
    return _bookingsWithTours.where((item) => 
      (item['booking'] as Booking).status == status
    ).toList();
  }

  Future<void> _handleCancelBooking(Booking booking, Tour tour) async {
    final cancelledBooking = Booking(
      id: booking.id,
      bookingCode: booking.bookingCode,
      userId: booking.userId,
      tourId: booking.tourId,
      bookingDate: booking.bookingDate,
      status: BookingStatus.cancelled,
      numberOfPeople: booking.numberOfPeople,
      customerName: booking.customerName,
      customerPhone: booking.customerPhone,
      seatNumbers: booking.seatNumbers,
    );
    
    await _bookingRepository.updateBooking(cancelledBooking);
    
    final updatedTour = Tour(
      id: tour.id,
      templateId: tour.templateId,
      name: tour.name,
      description: tour.description,
      departure: tour.departure,
      destination: tour.destination,
      accommodation: tour.accommodation,
      startDate: tour.startDate,
      endDate: tour.endDate,
      price: tour.price,
      availableSlots: tour.availableSlots + booking.numberOfPeople,
      totalSeats: tour.totalSeats,
      imageUrls: tour.imageUrls,
    );
    await _tourRepository.updateTour(updatedTour);
    
    await _loadBookings();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Hủy vé thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _handleSubmitReview(Booking booking, Tour tour, int rating, String comment) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final review = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.id,
      tourId: tour.id,
      bookingId: booking.id,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    await _reviewRepository.insertReview(review);
    await _loadBookings();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cảm ơn bạn đã đánh giá!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showReviewDialog(Booking booking, Tour tour) {
    showDialog(
      context: context,
      builder: (context) => ReviewDialog(
        booking: booking,
        tour: tour,
        onSubmit: (rating, comment) => _handleSubmitReview(booking, tour, rating, comment),
      ),
    );
  }

  void _showCancelDialog(Booking booking, Tour tour) {
    showDialog(
      context: context,
      builder: (context) => CancelBookingDialog(
        onConfirm: () => _handleCancelBooking(booking, tour),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BookingHistoryHeader(tabController: _tabController),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color.fromARGB(255, 59, 166, 237)))
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildTabContent(null),
                        _buildTabContent(BookingStatus.pending),
                        _buildTabContent(BookingStatus.confirmed),
                        _buildTabContent(BookingStatus.completed),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(BookingStatus? status) {
    final filteredBookings = _getFilteredBookings(status);
    
    if (filteredBookings.isEmpty) {
      return EmptyBookingState(status: status);
    }

    return BookingListView(
      bookings: filteredBookings,
      onRefresh: _loadBookings,
      onCancel: _showCancelDialog,
      onReview: _showReviewDialog,
    );
  }
}
