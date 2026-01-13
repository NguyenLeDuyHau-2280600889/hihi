import 'package:sqflite/sqflite.dart';
import '../models/accommodation.dart';
import 'database_helper.dart';

class AccommodationRepository {
  Future<void> insertAccommodation(Accommodation accommodation) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert(
      'accommodations',
      accommodation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Accommodation>> getAccommodationsByTourId(String tourTemplateId) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query(
      'accommodations',
      where: 'tourTemplateId = ?',
      whereArgs: [tourTemplateId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Accommodation.fromMap(map)).toList();
  }

  Future<void> updateAccommodation(Accommodation accommodation) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'accommodations',
      accommodation.toMap(),
      where: 'id = ?',
      whereArgs: [accommodation.id],
    );
  }

  Future<void> deleteAccommodation(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(
      'accommodations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
