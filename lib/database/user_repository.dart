import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'database_helper.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<User?> login(String email, String password) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isEmpty) return null;

    return _mapToUser(maps.first);
  }

  Future<bool> register(String name, String email, String password) async {
    final db = await _dbHelper.database;
    
    // Kiểm tra email đã tồn tại
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existing.isNotEmpty) return false;

    // Thêm user mới
    await db.insert('users', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'email': email,
      'name': name,
      'password': password,
      'role': 'customer',
    });

    return true;
  }

  Future<List<User>> getAllUsers() async {
    final db = await _dbHelper.database;
    final maps = await db.query('users');
    return maps.map((map) => _mapToUser(map)).toList();
  }

  Future<int> banUser(String userId, bool isBanned) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {'isBanned': isBanned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<User?> getUserById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: UserRole.values.firstWhere(
        (e) => e.toString() == map['role'],
        orElse: () => UserRole.customer,
      ),
      isBanned: (map['isBanned'] as int? ?? 0) == 1,
    );
  }

  Future<int> insertUser(User user, String password) async {
    final db = await _dbHelper.database;
    return await db.insert('users', {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'password': password,
      'role': user.role.toString().split('.').last,
    });
  }

  Future<int> updateUser(User user) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {
        'email': user.email,
        'name': user.name,
        'role': user.role.toString().split('.').last,
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  User _mapToUser(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: _parseRole(map['role'] as String),
    );
  }

  UserRole _parseRole(String role) {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      default:
        return UserRole.customer;
    }
  }
}
