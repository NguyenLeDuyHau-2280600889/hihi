import 'package:flutter/material.dart';
import 'tours_screen.dart';
import 'booking_history_screen.dart';
import 'reviews_screen.dart';
import 'account_screen.dart';
import 'customer_accommodations_tours_screen.dart';
import 'widgets/customer_main_widgets.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 2;

  void _handleItemTapped(int index) {
    setState(() => _currentIndex = index);
  }

  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return const CustomerAccommodationsToursScreen();
      case 1:
        return const BookingHistoryScreen();
      case 2:
        return const ToursScreen();
      case 3:
        return const ReviewsScreen();
      case 4:
        return const AccountScreen();
      default:
        return const ToursScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getCurrentScreen(),
      extendBody: true,
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentIndex,
        onItemTapped: _handleItemTapped,
      ),
    );
  }
}
