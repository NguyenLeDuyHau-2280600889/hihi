import 'package:flutter/material.dart';
import 'manage_tours_screen.dart';
import 'manage_bookings_screen.dart';
import 'manage_users_screen.dart';
import 'manage_reviews_screen.dart';
import 'select_tour_for_accommodation_screen.dart';
import '../customer/account_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ManageToursScreen(),
    const SelectTourForAccommodationScreen(),
    const ManageBookingsScreen(),
    const ManageUsersScreen(),
    const ManageReviewsScreen(),
    const AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 9,
        unselectedFontSize: 8,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.tour, size: 20), label: 'Tour'),
          BottomNavigationBarItem(icon: Icon(Icons.hotel, size: 20), label: 'Nơi ở'),
          BottomNavigationBarItem(icon: Icon(Icons.book, size: 20), label: 'Vé'),
          BottomNavigationBarItem(icon: Icon(Icons.people, size: 20), label: 'User'),
          BottomNavigationBarItem(icon: Icon(Icons.reviews, size: 20), label: 'Đánh giá'),
          BottomNavigationBarItem(icon: Icon(Icons.person, size: 20), label: 'Tài khoản'),
        ],
      ),
    );
  }
}
