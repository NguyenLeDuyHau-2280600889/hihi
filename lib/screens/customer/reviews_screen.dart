import 'package:flutter/material.dart';
import '../../models/review.dart';
import '../../models/tour.dart';
import '../../database/review_repository.dart';
import '../../database/tour_repository.dart';
import '../../services/auth_service.dart';
import 'widgets/reviews_widgets.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final ReviewRepository _reviewRepository = ReviewRepository();
  final TourRepository _tourRepository = TourRepository();
  List<Map<String, dynamic>> _reviewsWithDetails = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoading = true);
    
    final user = AuthService.currentUser;
    if (user != null) {
      final reviews = await _reviewRepository.getReviewsByUserId(user.id);
      _reviewsWithDetails = [];
      
      for (var review in reviews) {
        final tour = await _tourRepository.getTourById(review.tourId);
        if (tour != null) {
          _reviewsWithDetails.add({'review': review, 'tour': tour});
        }
      }
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đánh giá của tôi')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reviewsWithDetails.isEmpty
              ? const EmptyReviewsState()
              : ReviewsListView(
                  reviewsWithDetails: _reviewsWithDetails,
                  onRefresh: _loadReviews,
                ),
    );
  }
}
