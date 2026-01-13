import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/review.dart';
import '../../models/tour.dart';
import '../../models/user.dart';
import '../../models/booking.dart';
import '../../database/review_repository.dart';
import '../../database/tour_repository.dart';
import '../../database/user_repository.dart';
import '../../database/booking_repository.dart';

class ManageReviewsScreen extends StatefulWidget {
  const ManageReviewsScreen({super.key});

  @override
  State<ManageReviewsScreen> createState() => _ManageReviewsScreenState();
}

class _ManageReviewsScreenState extends State<ManageReviewsScreen> {
  final ReviewRepository _reviewRepository = ReviewRepository();
  final TourRepository _tourRepository = TourRepository();
  final UserRepository _userRepository = UserRepository();
  final BookingRepository _bookingRepository = BookingRepository();
  List<Map<String, dynamic>> _reviewsWithDetails = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoading = true);
    
    final reviews = await _reviewRepository.getAllReviews();
    _reviewsWithDetails = [];
    
    for (var review in reviews) {
      final tour = await _tourRepository.getTourById(review.tourId);
      final user = await _userRepository.getUserById(review.userId);
      Booking? booking;
      
      if (review.bookingId != null) {
        final bookings = await _bookingRepository.getAllBookings();
        try {
          booking = bookings.firstWhere((b) => b.id == review.bookingId);
        } catch (e) {
          booking = null;
        }
      }
      
      if (tour != null && user != null) {
        _reviewsWithDetails.add({
          'review': review,
          'tour': tour,
          'user': user,
          'booking': booking,
        });
      }
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Đánh giá', style: TextStyle(fontSize: 14))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reviewsWithDetails.isEmpty
              ? const Center(
                  child: Text('Chưa có đánh giá nào',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
                )
              : RefreshIndicator(
                  onRefresh: _loadReviews,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _reviewsWithDetails.length,
                    itemBuilder: (context, index) {
                      final review = _reviewsWithDetails[index]['review'] as Review;
                      final tour = _reviewsWithDetails[index]['tour'] as Tour;
                      final user = _reviewsWithDetails[index]['user'] as User;
                      final booking = _reviewsWithDetails[index]['booking'] as Booking?;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.amber,
                            child: Text(
                              review.rating.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(tour.name, style: const TextStyle(fontSize: 13)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Khách hàng: ${user.name}', 
                                  style: const TextStyle(fontSize: 11)),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.fingerprint, size: 10, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ID: ${user.id}',
                                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: List.generate(5, (i) => Icon(
                                  i < review.rating ? Icons.star : Icons.star_border,
                                  size: 14,
                                  color: Colors.amber,
                                )),
                              ),
                              if (booking != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Mã vé: ${booking.bookingCode}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'copy_id',
                                child: Row(
                                  children: [
                                    Icon(Icons.copy, size: 16, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('Sao chép User ID', style: TextStyle(fontSize: 12, color: Colors.blue)),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 16, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Xóa đánh giá', style: TextStyle(fontSize: 12, color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'copy_id') {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Đã sao chép User ID: ${user.id}'),
                                    backgroundColor: Colors.green,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              } else if (value == 'delete') {
                                _confirmDelete(context, review, tour);
                              }
                            },
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Thông tin đánh giá:', 
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text('Tour: ${tour.name}', 
                                      style: const TextStyle(fontSize: 12)),
                                  Text('Khách hàng: ${user.name}', 
                                      style: const TextStyle(fontSize: 12)),
                                  Text('Email: ${user.email}', 
                                      style: const TextStyle(fontSize: 12)),
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.fingerprint, size: 12, color: Colors.grey[700]),
                                        const SizedBox(width: 4),
                                        Text(
                                          'User ID: ${user.id}',
                                          style: TextStyle(fontSize: 11, color: Colors.grey[700], fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (booking != null)
                                    Text('Mã vé: ${booking.bookingCode}', 
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue)),
                                  const SizedBox(height: 8),
                                  Text('Đánh giá:', 
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  Row(
                                    children: List.generate(5, (i) => Icon(
                                      i < review.rating ? Icons.star : Icons.star_border,
                                      size: 16,
                                      color: Colors.amber,
                                    )),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      review.comment.isEmpty ? 'Không có nhận xét' : review.comment,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Ngày đánh giá: ${DateFormat('dd/MM/yyyy HH:mm').format(review.createdAt)}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  void _confirmDelete(BuildContext context, Review review, Tour tour) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: Text('Bạn có chắc muốn xóa đánh giá cho tour "${tour.name}"?', 
            style: const TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _reviewRepository.deleteReview(review.id);
              Navigator.pop(context);
              _loadReviews();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xóa đánh giá thành công!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
