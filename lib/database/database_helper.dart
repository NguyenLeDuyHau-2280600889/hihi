import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('travel_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // Tăng version từ 3 lên 4
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const textTypeNull = 'TEXT';

    // Bảng Users
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        email $textType,
        name $textType,
        password $textType,
        role $textType
      )
    ''');

    // Bảng Tour Templates
    await db.execute('''
      CREATE TABLE tour_templates (
        id $idType,
        name $textType,
        imageUrls $textType
      )
    ''');

    // Bảng Tours
    await db.execute('''
      CREATE TABLE tours (
        id $idType,
        templateId $textType,
        name $textType,
        description $textType,
        departure $textType,
        destination $textType,
        accommodation $textType,
        startDate $textType,
        endDate $textType,
        price $realType,
        availableSlots $intType,
        totalSeats $intType,
        imageUrls $textType
      )
    ''');

    // Bảng Bookings
    await db.execute('''
      CREATE TABLE bookings (
        id $idType,
        bookingCode $textType,
        userId $textType,
        tourId $textType,
        bookingDate $textType,
        status $textType,
        numberOfPeople $intType,
        customerName $textType,
        customerPhone $textType,
        seatNumbers $textType
      )
    ''');

    // Bảng Reviews
    await db.execute('''
      CREATE TABLE reviews (
        id $idType,
        userId $textType,
        tourId $textType,
        bookingId $textTypeNull,
        rating $intType,
        comment $textType,
        createdAt $textType
      )
    ''');

    // Bảng Chat Groups
    await db.execute('''
      CREATE TABLE chat_groups (
        id $idType,
        tourId $textType,
        name $textType,
        memberIds $textType,
        createdAt $textType
      )
    ''');

    // Bảng Chat Messages
    await db.execute('''
      CREATE TABLE chat_messages (
        id $idType,
        groupId $textType,
        userId $textType,
        message $textType,
        sentAt $textType
      )
    ''');

    // Bảng Accommodations - Cấu trúc mới với địa chỉ
    await db.execute('''
      CREATE TABLE accommodations(
        id TEXT PRIMARY KEY,
        tourTemplateId TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        address TEXT,
        latitude REAL,
        longitude REAL,
        daySingleRoomPrice REAL NOT NULL,
        dayDoubleRoomPrice REAL NOT NULL,
        dayTwinRoomPrice REAL NOT NULL,
        dayVipSinglePrice REAL NOT NULL,
        dayVipDoublePrice REAL NOT NULL,
        nightSingleRoomPrice REAL NOT NULL,
        nightDoubleRoomPrice REAL NOT NULL,
        nightTwinRoomPrice REAL NOT NULL,
        nightVipSinglePrice REAL NOT NULL,
        nightVipDoublePrice REAL NOT NULL,
        dayCheckInTime TEXT NOT NULL,
        dayCheckOutTime TEXT NOT NULL,
        nightCheckInTime TEXT NOT NULL,
        nightCheckOutTime TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrls TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Thêm dữ liệu mẫu
    await _insertInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE accommodations(
          id TEXT PRIMARY KEY,
          tourTemplateId TEXT NOT NULL,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          singleRoomPrice REAL NOT NULL,
          doubleRoomPrice REAL NOT NULL,
          twinRoomPrice REAL NOT NULL,
          vipRoomPrice REAL NOT NULL,
          description TEXT NOT NULL,
          imageUrls TEXT,
          createdAt TEXT NOT NULL
        )
      ''');
    }
    
    if (oldVersion < 3) {
      // Xóa bảng cũ và tạo lại với cấu trúc mới
      await db.execute('DROP TABLE IF EXISTS accommodations');
      await db.execute('''
        CREATE TABLE accommodations(
          id TEXT PRIMARY KEY,
          tourTemplateId TEXT NOT NULL,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          daySingleRoomPrice REAL NOT NULL,
          dayDoubleRoomPrice REAL NOT NULL,
          dayTwinRoomPrice REAL NOT NULL,
          dayVipSinglePrice REAL NOT NULL,
          dayVipDoublePrice REAL NOT NULL,
          nightSingleRoomPrice REAL NOT NULL,
          nightDoubleRoomPrice REAL NOT NULL,
          nightTwinRoomPrice REAL NOT NULL,
          nightVipSinglePrice REAL NOT NULL,
          nightVipDoublePrice REAL NOT NULL,
          dayCheckInTime TEXT NOT NULL,
          dayCheckOutTime TEXT NOT NULL,
          nightCheckInTime TEXT NOT NULL,
          nightCheckOutTime TEXT NOT NULL,
          description TEXT NOT NULL,
          imageUrls TEXT,
          createdAt TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 4) {
      // Thêm cột address, latitude, longitude vào bảng accommodations
      await db.execute('ALTER TABLE accommodations ADD COLUMN address TEXT');
      await db.execute('ALTER TABLE accommodations ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE accommodations ADD COLUMN longitude REAL');
    }
  }

  Future<void> _insertInitialData(Database db) async {
    // Thêm 3 tài khoản mẫu
    await db.insert('users', {
      'id': '1',
      'email': 'admin@travel.com',
      'name': 'Admin Travel',
      'password': '123456',
      'role': 'admin',
    });

    await db.insert('users', {
      'id': '2',
      'email': 'customer@travel.com',
      'name': 'Khách hàng',
      'password': '123456',
      'role': 'customer',
    });

    await db.insert('users', {
      'id': '3',
      'email': 'manager@travel.com',
      'name': 'Quản lý',
      'password': '123456',
      'role': 'manager',
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
