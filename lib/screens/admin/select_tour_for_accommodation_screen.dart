import 'package:flutter/material.dart';
import '../../models/tour_template.dart';
import '../../database/tour_template_repository.dart';
import '../../database/accommodation_repository.dart';
import 'manage_accommodations_screen.dart';

class SelectTourForAccommodationScreen extends StatefulWidget {
  const SelectTourForAccommodationScreen({super.key});

  @override
  State<SelectTourForAccommodationScreen> createState() => _SelectTourForAccommodationScreenState();
}

class _SelectTourForAccommodationScreenState extends State<SelectTourForAccommodationScreen> {
  final TourTemplateRepository _templateRepository = TourTemplateRepository();
  final AccommodationRepository _accommodationRepository = AccommodationRepository();
  List<TourTemplate> _templates = [];
  Map<String, int> _accommodationCounts = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);
    _templates = await _templateRepository.getAllTemplates();

    // Đếm số lượng nơi ở cho mỗi tour
    _accommodationCounts.clear();
    for (var template in _templates) {
      final accommodations = await _accommodationRepository.getAccommodationsByTourId(template.id);
      _accommodationCounts[template.id] = accommodations.length;
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn Tour - Quản lý Nơi Ở', style: TextStyle(fontSize: 14)),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _templates.isEmpty
              ? const Center(
                  child: Text('Chưa có tour nào.\nVui lòng thêm tour trước.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
                )
              : RefreshIndicator(
                  onRefresh: _loadTemplates,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                      final template = _templates[index];
                      final accommodationCount = _accommodationCounts[template.id] ?? 0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: template.imageUrls.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    template.imageUrls.first,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 60,
                                        height: 60,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image_not_supported),
                                      );
                                    },
                                  ),
                                )
                              : Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.tour),
                                ),
                          title: Text(template.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          subtitle: Text('$accommodationCount nơi ở', style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ManageAccommodationsScreen(tourTemplate: template),
                              ),
                            ).then((_) => _loadTemplates());
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
