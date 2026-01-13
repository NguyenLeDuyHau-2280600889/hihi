import 'package:sqflite/sqflite.dart';
import '../models/tour_template.dart';
import 'database_helper.dart';
import 'tour_repository.dart';
import 'review_repository.dart';

class TourTemplateRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final TourRepository _tourRepository = TourRepository();
  final ReviewRepository _reviewRepository = ReviewRepository();

  Future<List<TourTemplate>> getAllTemplates() async {
    final db = await _dbHelper.database;
    final maps = await db.query('tour_templates');
    
    List<TourTemplate> templates = [];
    for (var map in maps) {
      final template = await _mapToTemplateWithStats(map);
      templates.add(template);
    }
    
    return templates;
  }

  Future<TourTemplate?> getTemplateById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tour_templates',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return await _mapToTemplateWithStats(maps.first);
  }

  Future<int> insertTemplate(TourTemplate template) async {
    final db = await _dbHelper.database;
    return await db.insert('tour_templates', _templateToMap(template));
  }

  Future<int> updateTemplate(TourTemplate template) async {
    final db = await _dbHelper.database;
    return await db.update(
      'tour_templates',
      _templateToMap(template),
      where: 'id = ?',
      whereArgs: [template.id],
    );
  }

  Future<int> deleteTemplate(String id) async {
    final db = await _dbHelper.database;
    // Xóa tất cả tours thuộc template này
    await db.delete('tours', where: 'templateId = ?', whereArgs: [id]);
    return await db.delete(
      'tour_templates',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<TourTemplate> _mapToTemplateWithStats(Map<String, dynamic> map) async {
    final templateId = map['id'] as String;
    final tours = await _tourRepository.getToursByTemplateId(templateId);
    
    double totalRating = 0.0;
    int totalReviews = 0;
    
    for (var tour in tours) {
      final reviews = await _reviewRepository.getReviewsByTourId(tour.id);
      if (reviews.isNotEmpty) {
        totalRating += reviews.fold<int>(0, (sum, r) => sum + r.rating);
        totalReviews += reviews.length;
      }
    }
    
    double averageRating = totalReviews > 0 ? totalRating / totalReviews : 0.0;

    final imageUrlsStr = map['imageUrls'] as String;
    final imageUrls = imageUrlsStr.isEmpty ? <String>[] : imageUrlsStr.split('|||');
    final availableTrips = await getAvailableTripsCount(templateId);

    return TourTemplate(
      id: map['id'] as String,
      name: map['name'] as String,
      imageUrls: imageUrls,
      averageRating: averageRating,
      totalReviews: totalReviews,
      totalTrips: availableTrips,
    );
  }

  Map<String, dynamic> _templateToMap(TourTemplate template) {
    return {
      'id': template.id,
      'name': template.name,
      'imageUrls': template.imageUrls.join('|||'),
    };
  }

  Future<int> getAvailableTripsCount(String templateId) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final cutoffTime = now.add(const Duration(minutes: 30));
    
    final tours = await _tourRepository.getToursByTemplateId(templateId);
    
    final availableCount = tours.where((tour) {
      return tour.availableSlots > 0 && tour.startDate.isAfter(cutoffTime);
    }).length;
    
    return availableCount;
  }
}
