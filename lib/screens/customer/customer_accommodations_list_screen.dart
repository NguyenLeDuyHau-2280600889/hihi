import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../models/accommodation.dart';
import '../../database/accommodation_repository.dart';
import 'accommodation_detail_screen.dart';
import 'widgets/customer_accommodations_widgets.dart';

class CustomerAccommodationsListScreen extends StatefulWidget {
  final TourTemplate tourTemplate;

  const CustomerAccommodationsListScreen({super.key, required this.tourTemplate});

  @override
  State<CustomerAccommodationsListScreen> createState() => _CustomerAccommodationsListScreenState();
}

class _CustomerAccommodationsListScreenState extends State<CustomerAccommodationsListScreen> {
  final AccommodationRepository _accommodationRepository = AccommodationRepository();
  final TextEditingController _searchController = TextEditingController();
  
  List<Accommodation> _accommodations = [];
  List<Accommodation> _filteredAccommodations = [];
  bool _isLoading = false;
  String _selectedType = 'all';

  @override
  void initState() {
    super.initState();
    _loadAccommodations();
    _searchController.addListener(_filterAccommodations);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAccommodations() async {
    setState(() => _isLoading = true);
    _accommodations = await _accommodationRepository.getAccommodationsByTourId(widget.tourTemplate.id);
    _filteredAccommodations = _accommodations;
    setState(() => _isLoading = false);
  }

  void _filterAccommodations() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredAccommodations = _accommodations.where((accommodation) {
        final matchesSearch = accommodation.name.toLowerCase().contains(query) ||
            accommodation.address.toLowerCase().contains(query);
        final matchesType = _selectedType == 'all' || accommodation.type == _selectedType;
        return matchesSearch && matchesType;
      }).toList();
    });
  }

  void _handleTypeFilter(String type) {
    setState(() {
      _selectedType = type;
      _filterAccommodations();
    });
  }

  void _handleAccommodationTap(Accommodation accommodation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccommodationDetailScreen(
          accommodation: accommodation,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSearchOrFilter = _searchController.text.isNotEmpty || _selectedType != 'all';
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            AccommodationsHeader(
              tourTemplate: widget.tourTemplate,
              searchController: _searchController,
              selectedType: _selectedType,
              onTypeChanged: _handleTypeFilter,
            ),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredAccommodations.isEmpty
                      ? EmptyAccommodationsState(hasSearchOrFilter: hasSearchOrFilter)
                      : AccommodationsListView(
                          accommodations: _filteredAccommodations,
                          onRefresh: _loadAccommodations,
                          onAccommodationTap: _handleAccommodationTap,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
