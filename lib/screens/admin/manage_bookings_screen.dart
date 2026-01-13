import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/booking.dart';
import '../../models/tour.dart';
import '../../models/user.dart';
import '../../database/booking_repository.dart';
import '../../database/tour_repository.dart';
import '../../database/user_repository.dart';

class ManageBookingsScreen extends StatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  State<ManageBookingsScreen> createState() => _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen> {
  final BookingRepository _bookingRepository = BookingRepository();
  final TourRepository _tourRepository = TourRepository();
  final UserRepository _userRepository = UserRepository();
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _bookingsWithDetails = [];
  List<Map<String, dynamic>> _filteredBookings = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    
    // Cập nhật trạng thái completed
    await _bookingRepository.updateCompletedBookings();
    
    final bookings = await _bookingRepository.getAllBookings();
    _bookingsWithDetails = [];
    
    for (var booking in bookings) {
      final tour = await _tourRepository.getTourById(booking.tourId);
      final user = await _userRepository.getUserById(booking.userId);
      
      if (tour != null && user != null) {
        _bookingsWithDetails.add({
          'booking': booking,
          'tour': tour,
          'user': user,
        });
      }
    }
    
    _filteredBookings = _bookingsWithDetails;
    setState(() => _isLoading = false);
  }

  void _searchBookings(String keyword) {
    setState(() {
      if (keyword.isEmpty) {
        _filteredBookings = _bookingsWithDetails;
      } else {
        _filteredBookings = _bookingsWithDetails.where((item) {
          final booking = item['booking'] as Booking;
          return booking.bookingCode.toLowerCase().contains(keyword.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Vé', style: TextStyle(fontSize: 14))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchBookings,
              decoration: InputDecoration(
                hintText: 'Tìm mã vé (VD: 12AB)...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredBookings.isEmpty
                    ? Center(
                        child: Text(
                          _searchController.text.isEmpty 
                              ? 'Chưa có vé nào được đặt'
                              : 'Không tìm thấy vé',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _filteredBookings.length,
                          itemBuilder: (context, index) {
                            final booking = _filteredBookings[index]['booking'] as Booking;
                            final tour = _filteredBookings[index]['tour'] as Tour;
                            final user = _filteredBookings[index]['user'] as User;
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ExpansionTile(
                                title: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        booking.bookingCode,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(tour.name, 
                                          style: const TextStyle(fontSize: 13),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Khách: ${booking.customerName}', 
                                        style: const TextStyle(fontSize: 11)),
                                    Text(
                                      'Trạng thái: ${_getStatusText(booking.status)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _getStatusColor(booking.status),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (booking.status == BookingStatus.pending)
                                      IconButton(
                                        icon: const Icon(Icons.check_circle, size: 20, color: Colors.green),
                                        onPressed: () => _confirmBooking(booking),
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                      onPressed: () => _deleteBooking(booking, tour),
                                    ),
                                  ],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Thông tin đặt vé:', 
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text('Mã vé: ${booking.bookingCode}', 
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue)),
                                        Text('Tên khách: ${booking.customerName}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('SĐT: ${booking.customerPhone}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Email: ${user.email}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Số người: ${booking.numberOfPeople}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Ngày đặt: ${DateFormat('dd/MM/yyyy HH:mm').format(booking.bookingDate)}',
                                            style: const TextStyle(fontSize: 12)),
                                        const SizedBox(height: 8),
                                        Text('Thông tin tour:', 
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text('Tour: ${tour.name}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Điểm đi: ${tour.departure}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Điểm đến: ${tour.destination}', 
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Khởi hành: ${DateFormat('dd/MM/yyyy HH:mm').format(tour.startDate)}',
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Kết thúc: ${DateFormat('dd/MM/yyyy HH:mm').format(tour.endDate)}',
                                            style: const TextStyle(fontSize: 12)),
                                        Text('Tổng tiền: ${NumberFormat('#,###').format(tour.price * booking.numberOfPeople)} VND',
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _confirmBooking(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận vé', style: TextStyle(fontSize: 14)),
        content: const Text('Bạn có chắc muốn xác nhận vé này?', 
            style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              final confirmedBooking = Booking(
                id: booking.id,
                bookingCode: booking.bookingCode,
                userId: booking.userId,
                tourId: booking.tourId,
                bookingDate: booking.bookingDate,
                status: BookingStatus.confirmed,
                numberOfPeople: booking.numberOfPeople,
                customerName: booking.customerName,
                customerPhone: booking.customerPhone,
                seatNumbers: booking.seatNumbers,
              );
              
              await _bookingRepository.updateBooking(confirmedBooking);
              Navigator.pop(context);
              _loadBookings();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xác nhận vé thành công!'), 
                    backgroundColor: Colors.green),
              );
            },
            child: const Text('Xác nhận', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _deleteBooking(Booking booking, Tour tour) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: const Text('Bạn có chắc muốn xóa vé này?', 
            style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              // Hoàn lại số chỗ nếu chưa hủy
              if (booking.status != BookingStatus.cancelled) {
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
              }
              
              await _bookingRepository.deleteBooking(booking.id);
              Navigator.pop(context);
              _loadBookings();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xóa vé thành công!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  String _getStatusText(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return 'Đã xác nhận';
      case BookingStatus.cancelled:
        return 'Đã hủy';
      case BookingStatus.completed:
        return 'Hoàn thành';
      default:
        return 'Chờ xác nhận';
    }
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.completed:
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }
}
