import 'package:sqflite/sqflite.dart';
import '../models/tour.dart';
import 'database_helper.dart';
import 'review_repository.dart';

class TourRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ReviewRepository _reviewRepository = ReviewRepository();

  Future<List<Tour>> getAllTours() async {
    final db = await _dbHelper.database;
    final maps = await db.query('tours', orderBy: 'startDate DESC');
    List<Tour> tours = [];
    
    for (var map in maps) {
      final tour = await _mapToTourWithRating(map);
      tours.add(tour);
    }
    
    return tours;
  }

  Future<Tour?> getTourById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tours',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return await _mapToTourWithRating(maps.first);
  }

  Future<List<Tour>> searchTours(String keyword) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tours',
      where: 'name LIKE ? OR destination LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
    );
    
    List<Tour> tours = [];
    for (var map in maps) {
      final tour = await _mapToTourWithRating(map);
      tours.add(tour);
    }
    
    return tours;
  }

  Future<int> insertTour(Tour tour) async {
    final db = await _dbHelper.database;
    return await db.insert('tours', _tourToMap(tour));
  }

  Future<int> updateTour(Tour tour) async {
    final db = await _dbHelper.database;
    return await db.update(
      'tours',
      _tourToMap(tour),
      where: 'id = ?',
      whereArgs: [tour.id],
    );
  }

  Future<int> deleteTour(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'tours',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Tour>> getToursByTemplateId(String templateId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tours',
      where: 'templateId = ?',
      whereArgs: [templateId],
      orderBy: 'startDate DESC',
    );
    
    List<Tour> tours = [];
    for (var map in maps) {
      final tour = await _mapToTourWithRating(map);
      tours.add(tour);
    }
    
    return tours;
  }

  Future<Tour> _mapToTourWithRating(Map<String, dynamic> map) async {
    final tourId = map['id'] as String;
    final reviews = await _reviewRepository.getReviewsByTourId(tourId);
    
    double averageRating = 0.0;
    if (reviews.isNotEmpty) {
      final totalRating = reviews.fold<int>(0, (sum, review) => sum + review.rating);
      averageRating = totalRating / reviews.length;
    }

    final imageUrlsStr = map['imageUrls'] as String;
    final imageUrls = imageUrlsStr.isEmpty 
        ? <String> []
        : imageUrlsStr.split('|||');

    return Tour(
      id: map['id'] as String,
      templateId: map['templateId'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      departure: map['departure'] as String,
      destination: map['destination'] as String,
      accommodation: map['accommodation'] as String,
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      price: map['price'] as double,
      availableSlots: map['availableSlots'] as int,
      totalSeats: map['totalSeats'] as int,
      imageUrls: imageUrls,
      averageRating: averageRating,
      totalReviews: reviews.length,
    );
  }

  Map<String, dynamic> _tourToMap(Tour tour) {
    return {
      'id': tour.id,
      'templateId': tour.templateId,
      'name': tour.name,
      'description': tour.description,
      'departure': tour.departure,
      'destination': tour.destination,
      'accommodation': tour.accommodation,
      'startDate': tour.startDate.toIso8601String(),
      'endDate': tour.endDate.toIso8601String(),
      'price': tour.price,
      'availableSlots': tour.availableSlots,
      'totalSeats': tour.totalSeats,
      'imageUrls': tour.imageUrls.join('|||'),
    };
  }
}
