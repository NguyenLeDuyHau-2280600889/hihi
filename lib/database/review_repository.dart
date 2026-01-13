import 'package:sqflite/sqflite.dart';
import '../models/review.dart';
import 'database_helper.dart';

class ReviewRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Review>> getAllReviews() async {
    final db = await _dbHelper.database;
    final maps = await db.query('reviews', orderBy: 'createdAt DESC');
    return maps.map((map) => _mapToReview(map)).toList();
  }

  Future<List<Review>> getReviewsByTourId(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reviews',
      where: 'tourId = ?',
      whereArgs: [tourId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => _mapToReview(map)).toList();
  }

  Future<List<Review>> getReviewsByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reviews',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => _mapToReview(map)).toList();
  }

  Future<int> insertReview(Review review) async {
    final db = await _dbHelper.database;
    return await db.insert('reviews', _reviewToMap(review));
  }

  Future<int> deleteReview(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'reviews',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Review?> getReviewByBookingId(String bookingId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reviews',
      where: 'bookingId = ?',
      whereArgs: [bookingId],
    );

    if (maps.isEmpty) return null;
    return _mapToReview(maps.first);
  }

  Future<List<Map<String, dynamic>>> getReviewsWithCustomerName(String tourId) async {
    final db = await _dbHelper.database;
    
    final maps = await db.rawQuery('''
      SELECT r.*, u.name as customerName
      FROM reviews r
      INNER JOIN users u ON r.userId = u.id
      WHERE r.tourId = ?
      ORDER BY r.createdAt DESC
    ''', [tourId]);
    
    return maps;
  }

  Future<List<Map<String, dynamic>>> getReviewsByTemplateIdWithCustomerName(String templateId) async {
    final db = await _dbHelper.database;

    final maps = await db.rawQuery('''
      SELECT r.*, u.name as customerName
      FROM reviews r
      INNER JOIN tours t ON r.tourId = t.id
      INNER JOIN users u ON r.userId = u.id
      WHERE t.templateId = ?
      ORDER BY r.createdAt DESC
    ''', [templateId]);

    return maps;
  }

  Review _mapToReview(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String,
      userId: map['userId'] as String,
      tourId: map['tourId'] as String,
      bookingId: map['bookingId'] as String?,
      rating: map['rating'] as int,
      comment: map['comment'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> _reviewToMap(Review review) {
    return {
      'id': review.id,
      'userId': review.userId,
      'tourId': review.tourId,
      'bookingId': review.bookingId,
      'rating': review.rating,
      'comment': review.comment,
      'createdAt': review.createdAt.toIso8601String(),
    };
  }
}
