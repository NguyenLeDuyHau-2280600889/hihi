import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../database/tour_template_repository.dart';
import '../../database/accommodation_repository.dart';
import 'customer_accommodations_list_screen.dart';
import 'widgets/customer_accommodations_tours_widgets.dart';

class CustomerAccommodationsToursScreen extends StatefulWidget {
  const CustomerAccommodationsToursScreen({super.key});

  @override
  State<CustomerAccommodationsToursScreen> createState() => _CustomerAccommodationsToursScreenState();
}

class _CustomerAccommodationsToursScreenState extends State<CustomerAccommodationsToursScreen> {
  final TourTemplateRepository _templateRepository = TourTemplateRepository();
  final AccommodationRepository _accommodationRepository = AccommodationRepository();
  final TextEditingController _searchController = TextEditingController();
  
  List<TourTemplate> _templates = [];
  List<TourTemplate> _filteredTemplates = [];
  Map<String, int> _accommodationCounts = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
    _searchController.addListener(_filterTemplates);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);
    _templates = await _templateRepository.getAllTemplates();
    
    _accommodationCounts.clear();
    for (var template in _templates) {
      final accommodations = await _accommodationRepository.getAccommodationsByTourId(template.id);
      _accommodationCounts[template.id] = accommodations.length;
    }
    
    _filteredTemplates = _templates;
    setState(() => _isLoading = false);
  }

  void _filterTemplates() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredTemplates = _templates;
      } else {
        _filteredTemplates = _templates
            .where((template) => template.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _handleTourTap(TourTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerAccommodationsListScreen(
          tourTemplate: template,
        ),
      ),
    ).then((_) => _loadTemplates());
  }

  @override
  Widget build(BuildContext context) {
    final hasSearch = _searchController.text.isNotEmpty;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AccommodationsToursHeader(searchController: _searchController),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTemplates.isEmpty
                      ? EmptyToursState(hasSearch: hasSearch)
                      : ToursListView(
                          templates: _filteredTemplates,
                          accommodationCounts: _accommodationCounts,
                          onRefresh: _loadTemplates,
                          onTourTap: _handleTourTap,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
