import 'package:sqflite/sqflite.dart';
import '../models/booking.dart';
import 'database_helper.dart';

class BookingRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Booking>> getAllBookings() async {
    final db = await _dbHelper.database;
    final maps = await db.query('bookings', orderBy: 'bookingDate DESC');
    return maps.map((map) => _mapToBooking(map)).toList();
  }

  Future<List<Booking>> getBookingsByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bookings',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'bookingDate DESC',
    );
    return maps.map((map) => _mapToBooking(map)).toList();
  }

  Future<List<Booking>> getBookingsByTourId(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bookings',
      where: 'tourId = ?',
      whereArgs: [tourId],
    );
    return maps.map((map) => _mapToBooking(map)).toList();
  }

  Future<int> insertBooking(Booking booking) async {
    final db = await _dbHelper.database;
    return await db.insert('bookings', _bookingToMap(booking));
  }

  Future<int> updateBooking(Booking booking) async {
    final db = await _dbHelper.database;
    return await db.update(
      'bookings',
      _bookingToMap(booking),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  Future<int> deleteBooking(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Booking>> searchByBookingCode(String code) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bookings',
      where: 'bookingCode LIKE ?',
      whereArgs: ['%$code%'],
    );
    return maps.map((map) => _mapToBooking(map)).toList();
  }

  Future<void> updateCompletedBookings() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    
    // Lấy tất cả bookings chưa hoàn thành
    final bookings = await db.rawQuery('''
      SELECT b.*, t.endDate 
      FROM bookings b
      INNER JOIN tours t ON b.tourId = t.id
      WHERE b.status = 'confirmed'
    ''');

    for (var booking in bookings) {
      final endDate = DateTime.parse(booking['endDate'] as String);
      if (now.isAfter(endDate)) {
        await db.update(
          'bookings',
          {'status': 'completed'},
          where: 'id = ?',
          whereArgs: [booking['id']],
        );
      }
    }
  }

  Future<List<int>> getBookedSeatsForTour(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bookings',
      where: 'tourId = ? AND status != ?',
      whereArgs: [tourId, 'cancelled'],
    );
    
    List<int> bookedSeats = [];
    for (var map in maps) {
      final seatNumbersStr = map['seatNumbers'] as String;
      if (seatNumbersStr.isNotEmpty) {
        bookedSeats.addAll(
          seatNumbersStr.split(',').map((s) => int.parse(s)).toList()
        );
      }
    }
    return bookedSeats;
  }

  Booking _mapToBooking(Map<String, dynamic> map) {
    final seatNumbersStr = map['seatNumbers'] as String;
    final seatNumbers = seatNumbersStr.isEmpty 
        ? <int> []
        : seatNumbersStr.split(',').map((s) => int.parse(s)).toList();
    
    return Booking(
      id: map['id'] as String,
      bookingCode: map['bookingCode'] as String,
      userId: map['userId'] as String,
      tourId: map['tourId'] as String,
      bookingDate: DateTime.parse(map['bookingDate'] as String),
      status: _parseStatus(map['status'] as String),
      numberOfPeople: map['numberOfPeople'] as int,
      customerName: map['customerName'] as String,
      customerPhone: map['customerPhone'] as String,
      seatNumbers: seatNumbers,
    );
  }

  Map<String, dynamic> _bookingToMap(Booking booking) {
    return {
      'id': booking.id,
      'bookingCode': booking.bookingCode,
      'userId': booking.userId,
      'tourId': booking.tourId,
      'bookingDate': booking.bookingDate.toIso8601String(),
      'status': booking.status.toString().split('.').last,
      'numberOfPeople': booking.numberOfPeople,
      'customerName': booking.customerName,
      'customerPhone': booking.customerPhone,
      'seatNumbers': booking.seatNumbers.join(','),
    };
  }

  BookingStatus _parseStatus(String status) {
    switch (status) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'completed':
        return BookingStatus.completed;
      default:
        return BookingStatus.pending;
    }
  }
}
