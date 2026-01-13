import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../models/tour.dart';
import '../../database/tour_repository.dart';
import 'tour_detail_screen.dart';
import 'tour_reviews_screen.dart';
import 'widgets/tour_template_trips_widgets.dart';

class TourTemplateTripsScreen extends StatefulWidget {
  final TourTemplate template;

  const TourTemplateTripsScreen({super.key, required this.template});

  @override
  State<TourTemplateTripsScreen> createState() => _TourTemplateTripsScreenState();
}

class _TourTemplateTripsScreenState extends State<TourTemplateTripsScreen> {
  final TourRepository _tourRepository = TourRepository();
  int _selectedImageIndex = 0;
  List<Tour> _trips = [];
  List<Tour> _availableTrips = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    _trips = await _tourRepository.getToursByTemplateId(widget.template.id);
    _filterAvailableTrips();
    setState(() => _isLoading = false);
  }

  void _filterAvailableTrips() {
    final now = DateTime.now();
    final cutoffTime = now.add(const Duration(minutes: 30));
    
    _availableTrips = _trips.where((trip) {
      // Loại bỏ chuyến đi hết chỗ
      if (trip.availableSlots <= 0) return false;
      
      // Loại bỏ chuyến đi sắp khởi hành trong 30 phút
      if (trip.startDate.isBefore(cutoffTime)) return false;
      
      return true;
    }).toList();
  }

  void _handleImageSelected(int index) {
    setState(() => _selectedImageIndex = index);
  }

  void _handleViewReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TourReviewsScreen(template: widget.template),
      ),
    );
  }

  void _handleTripTap(Tour trip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TourDetailScreen(tour: trip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TourTemplateTripsBody(
      template: widget.template,
      selectedImageIndex: _selectedImageIndex,
      onImageSelected: _handleImageSelected,
      availableTripsCount: _availableTrips.length,
      onViewReviews: _handleViewReviews,
      isLoading: _isLoading,
      availableTrips: _availableTrips,
      onTripTap: _handleTripTap,
    );
  }
}
