import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../database/review_repository.dart';
import 'widgets/tour_reviews_widgets.dart';

class TourReviewsScreen extends StatefulWidget {
  final TourTemplate template;

  const TourReviewsScreen({super.key, required this.template});

  @override
  State<TourReviewsScreen> createState() => _TourReviewsScreenState();
}

class _TourReviewsScreenState extends State<TourReviewsScreen> {
  final ReviewRepository _reviewRepository = ReviewRepository();
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = false;
  int _selectedFilter = 0;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoading = true);
    _reviews = await _reviewRepository.getReviewsByTemplateIdWithCustomerName(widget.template.id);
    setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> _getFilteredReviews() {
    if (_selectedFilter == 0) return _reviews;
    return _reviews.where((r) => r['rating'] == _selectedFilter).toList();
  }

  void _handleFilterChanged(int filter) {
    setState(() => _selectedFilter = filter);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const TourReviewsAppBar(),
      body: TourReviewsBody(
        template: widget.template,
        reviews: _reviews,
        filteredReviews: _getFilteredReviews(),
        selectedFilter: _selectedFilter,
        onFilterChanged: _handleFilterChanged,
        isLoading: _isLoading,
      ),
    );
  }
}
