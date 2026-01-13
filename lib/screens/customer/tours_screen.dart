import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../database/tour_template_repository.dart';
import '../../database/tour_repository.dart';
import '../../l10n/app_localizations.dart';
import 'tour_template_trips_screen.dart';
import 'widgets/tours_widgets.dart';

class ToursScreen extends StatefulWidget {
  const ToursScreen({super.key});

  @override
  State<ToursScreen> createState() => _ToursScreenState();
}

class _ToursScreenState extends State<ToursScreen> {
  final _searchController = TextEditingController();
  final TourTemplateRepository _templateRepository = TourTemplateRepository();
  final TourRepository _tourRepository = TourRepository();
  List<TourTemplate> _templates = [];
  List<TourTemplate> _filteredTemplates = [];
  Map<String, int> _availableTripsCount = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);
    _templates = await _templateRepository.getAllTemplates();
    await _loadAvailableTripsCount();
    _filteredTemplates = _templates;
    setState(() => _isLoading = false);
  }

  Future<void> _loadAvailableTripsCount() async {
    final now = DateTime.now();
    final cutoffTime = now.add(const Duration(minutes: 30));
    
    for (var template in _templates) {
      final tours = await _tourRepository.getToursByTemplateId(template.id);
      final availableCount = tours.where((tour) {
        return tour.availableSlots > 0 && tour.startDate.isAfter(cutoffTime);
      }).length;
      _availableTripsCount[template.id] = availableCount;
    }
  }

  void _handleSearch(String keyword) {
    setState(() {
      if (keyword.isEmpty) {
        _filteredTemplates = _templates;
      } else {
        _filteredTemplates = _templates.where((template) =>
          template.name.toLowerCase().contains(keyword.toLowerCase())
        ).toList();
      }
    });
  }

  void _handleTourTap(TourTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TourTemplateTripsScreen(template: template),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return ToursScaffold(
      searchController: _searchController,
      onSearchChanged: _handleSearch,
      isLoading: _isLoading,
      filteredTemplates: _filteredTemplates,
      availableTripsCount: _availableTripsCount,
      onRefresh: _loadTemplates,
      onTourTap: _handleTourTap,
      localizations: localizations,
    );
  }
}
