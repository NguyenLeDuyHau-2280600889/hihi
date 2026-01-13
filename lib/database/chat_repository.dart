import 'package:sqflite/sqflite.dart';
import '../models/chat_group.dart';
import 'database_helper.dart';

class ChatRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Chat Groups
  Future<List<ChatGroup>> getAllChatGroups() async {
    final db = await _dbHelper.database;
    final maps = await db.query('chat_groups', orderBy: 'createdAt DESC');
    return maps.map((map) => _mapToChatGroup(map)).toList();
  }

  Future<List<ChatGroup>> getChatGroupsByTourId(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'chat_groups',
      where: 'tourId = ?',
      whereArgs: [tourId],
    );
    return maps.map((map) => _mapToChatGroup(map)).toList();
  }

  Future<int> insertChatGroup(ChatGroup group) async {
    final db = await _dbHelper.database;
    return await db.insert('chat_groups', _chatGroupToMap(group));
  }

  Future<int> deleteChatGroup(String id) async {
    final db = await _dbHelper.database;
    // Xóa cả messages trong group
    await db.delete('chat_messages', where: 'groupId = ?', whereArgs: [id]);
    return await db.delete('chat_groups', where: 'id = ?', whereArgs: [id]);
  }

  // Chat Messages
  Future<List<ChatMessage>> getMessagesByGroupId(String groupId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'chat_messages',
      where: 'groupId = ?',
      whereArgs: [groupId],
      orderBy: 'sentAt ASC',
    );
    return maps.map((map) => _mapToChatMessage(map)).toList();
  }

  Future<int> insertMessage(ChatMessage message) async {
    final db = await _dbHelper.database;
    return await db.insert('chat_messages', _messageToMap(message));
  }

  Future<int> deleteMessage(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'chat_messages',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  ChatGroup _mapToChatGroup(Map<String, dynamic> map) {
    return ChatGroup(
      id: map['id'] as String,
      tourId: map['tourId'] as String,
      name: map['name'] as String,
      memberIds: (map['memberIds'] as String).split(','),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> _chatGroupToMap(ChatGroup group) {
    return {
      'id': group.id,
      'tourId': group.tourId,
      'name': group.name,
      'memberIds': group.memberIds.join(','),
      'createdAt': group.createdAt.toIso8601String(),
    };
  }

  ChatMessage _mapToChatMessage(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      groupId: map['groupId'] as String,
      userId: map['userId'] as String,
      message: map['message'] as String,
      sentAt: DateTime.parse(map['sentAt'] as String),
    );
  }

  Map<String, dynamic> _messageToMap(ChatMessage message) {
    return {
      'id': message.id,
      'groupId': message.groupId,
      'userId': message.userId,
      'message': message.message,
      'sentAt': message.sentAt.toIso8601String(),
    };
  }
}
