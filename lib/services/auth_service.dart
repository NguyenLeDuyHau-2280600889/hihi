import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../database/user_repository.dart';

class AuthService {
  static User? currentUser;
  static final UserRepository _userRepository = UserRepository();
  
  // Keys cho SharedPreferences
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserId = 'userId';
  static const String _keyUserName = 'userName';
  static const String _keyUserEmail = 'userEmail';
  static const String _keyUserRole = 'userRole';

  static Future<User?> login(String email, String password) async {
    currentUser = await _userRepository.login(email, password);
    
    // Kiểm tra tài khoản có bị ban không
    if (currentUser != null && currentUser!.isBanned) {
      currentUser = null;
      return null; // Tài khoản bị ban, không cho đăng nhập
    }
    
    // Lưu thông tin đăng nhập vào SharedPreferences
    if (currentUser != null) {
      await _saveLoginState(currentUser!);
    }
    
    return currentUser;
  }

  static Future<void> logout() async {
    currentUser = null;
    await _clearLoginState();
  }

  static Future<bool> register(String name, String email, String password) async {
    return await _userRepository.register(name, email, password);
  }

  // Lưu trạng thái đăng nhập
  static Future<void> _saveLoginState(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, user.id);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserRole, user.role.toString());
  }

  // Xóa trạng thái đăng nhập
  static Future<void> _clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserRole);
  }

  // Kiểm tra xem người dùng đã đăng nhập chưa
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Lấy thông tin user đã lưu
  static Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return null;
    
    try {
      final id = prefs.getString(_keyUserId);
      final name = prefs.getString(_keyUserName);
      final email = prefs.getString(_keyUserEmail);
      final roleString = prefs.getString(_keyUserRole);
      
      if (id == null || name == null || email == null || roleString == null) {
        return null;
      }
      
      // Parse UserRole từ string
      UserRole role = UserRole.customer;
      if (roleString.contains('admin')) {
        role = UserRole.admin;
      } else if (roleString.contains('manager')) {
        role = UserRole.manager;
      }
      
      final user = User(
        id: id,
        name: name,
        email: email,
        role: role,
      );
      
      currentUser = user;
      return user;
    } catch (e) {
      await _clearLoginState();
      return null;
    }
  }
}
