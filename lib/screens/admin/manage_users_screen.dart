import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../database/user_repository.dart';
import '../../services/auth_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> with SingleTickerProviderStateMixin {
  final UserRepository _userRepository = UserRepository();
  final TextEditingController _searchController = TextEditingController();
  List<User> _allUsers = [];
  List<User> _admins = [];
  List<User> _managers = [];
  List<User> _customers = [];
  List<User> _filteredAdmins = [];
  List<User> _filteredManagers = [];
  List<User> _filteredCustomers = [];
  bool _isLoading = false;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUsers();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    _allUsers = await _userRepository.getAllUsers();
    
    _admins = _allUsers.where((u) => u.role == UserRole.admin).toList();
    _managers = _allUsers.where((u) => u.role == UserRole.manager).toList();
    _customers = _allUsers.where((u) => u.role == UserRole.customer).toList();
    
    _filteredAdmins = _admins;
    _filteredManagers = _managers;
    _filteredCustomers = _customers;
    
    setState(() => _isLoading = false);
  }

  void _searchUsers(String keyword) {
    setState(() {
      if (keyword.isEmpty) {
        _filteredAdmins = _admins;
        _filteredManagers = _managers;
        _filteredCustomers = _customers;
      } else {
        final lowercaseKeyword = keyword.toLowerCase();
        _filteredAdmins = _admins.where((user) =>
          user.name.toLowerCase().contains(lowercaseKeyword) ||
          user.id.toLowerCase().contains(lowercaseKeyword) ||
          user.email.toLowerCase().contains(lowercaseKeyword)
        ).toList();
        
        _filteredManagers = _managers.where((user) =>
          user.name.toLowerCase().contains(lowercaseKeyword) ||
          user.id.toLowerCase().contains(lowercaseKeyword) ||
          user.email.toLowerCase().contains(lowercaseKeyword)
        ).toList();
        
        _filteredCustomers = _customers.where((user) =>
          user.name.toLowerCase().contains(lowercaseKeyword) ||
          user.id.toLowerCase().contains(lowercaseKeyword) ||
          user.email.toLowerCase().contains(lowercaseKeyword)
        ).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Người dùng', style: TextStyle(fontSize: 14)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: TextField(
                  controller: _searchController,
                  onChanged: _searchUsers,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên, ID hoặc email...',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _searchUsers('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              TabBar(
                controller: _tabController!,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.admin_panel_settings, size: 16),
                        const SizedBox(width: 4),
                        Text('Admin (${_filteredAdmins.length})', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.manage_accounts, size: 16),
                        const SizedBox(width: 4),
                        Text('QL (${_filteredManagers.length})', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people, size: 16),
                        const SizedBox(width: 4),
                        Text('KH (${_filteredCustomers.length})', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController!,
              children: [
                _buildUserList(_filteredAdmins, UserRole.admin),
                _buildUserList(_filteredManagers, UserRole.manager),
                _buildUserList(_filteredCustomers, UserRole.customer),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUserList(List<User> users, UserRole roleFilter) {
    if (users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Không tìm thấy người dùng'
                  : 'Chưa có người dùng nào',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          final isCurrentUser = user.id == AuthService.currentUser?.id;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: user.isBanned ? Colors.red.shade50 : Colors.white,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: user.isBanned 
                        ? Colors.red.shade300 
                        : _getRoleColor(user.role),
                    child: Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  if (user.isBanned)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.block,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      user.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        decoration: user.isBanned ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (isCurrentUser)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Bạn',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.fingerprint, size: 11, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'ID: ${user.id}',
                          style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.email, size: 11, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          user.email,
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getRoleColor(user.role).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getRoleText(user.role),
                          style: TextStyle(
                            fontSize: 10,
                            color: _getRoleColor(user.role),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (user.isBanned)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Đã bị ban',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              trailing: !isCurrentUser
                  ? PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'copy_id',
                          child: Row(
                            children: [
                              Icon(Icons.copy, size: 16, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Sao chép ID', style: TextStyle(fontSize: 12, color: Colors.blue)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 16),
                              SizedBox(width: 8),
                              Text('Sửa', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: user.isBanned ? 'unban' : 'ban',
                          child: Row(
                            children: [
                              Icon(
                                user.isBanned ? Icons.check_circle : Icons.block,
                                size: 16,
                                color: user.isBanned ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                user.isBanned ? 'Bỏ ban' : 'Ban',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: user.isBanned ? Colors.green : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 16, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Xóa', style: TextStyle(fontSize: 12, color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'copy_id') {
                          // Copy ID to clipboard
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã sao chép ID: ${user.id}'),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        } else if (value == 'edit') {
                          _showUserDialog(context, user: user);
                        } else if (value == 'ban' || value == 'unban') {
                          _confirmBanUser(context, user);
                        } else if (value == 'delete') {
                          _confirmDelete(context, user);
                        }
                      },
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  void _confirmBanUser(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          user.isBanned ? 'Xác nhận bỏ ban' : 'Xác nhận ban tài khoản',
          style: const TextStyle(fontSize: 14),
        ),
        content: Text(
          user.isBanned
              ? 'Bạn có chắc muốn bỏ ban tài khoản "${user.name}"?'
              : 'Bạn có chắc muốn ban tài khoản "${user.name}"?\nTài khoản này sẽ không thể đăng nhập.',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _userRepository.banUser(user.id, !user.isBanned);
              Navigator.pop(context);
              _loadUsers();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      user.isBanned
                          ? 'Đã bỏ ban tài khoản thành công!'
                          : 'Đã ban tài khoản thành công!',
                    ),
                    backgroundColor: user.isBanned ? Colors.green : Colors.orange,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: user.isBanned ? Colors.green : Colors.orange,
            ),
            child: Text(
              user.isBanned ? 'Bỏ ban' : 'Ban',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showUserDialog(BuildContext context, {User? user}) {
    final isEdit = user != null;
    final nameController = TextEditingController(text: user?.name ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final passwordController = TextEditingController();
    UserRole selectedRole = user?.role ?? UserRole.customer;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEdit ? 'Sửa người dùng' : 'Thêm người dùng', 
              style: const TextStyle(fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isEdit)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.fingerprint, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ID: ${user!.id}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (isEdit) const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                  enabled: !isEdit,
                ),
                const SizedBox(height: 12),
                if (!isEdit)
                  TextField(
                    controller: passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Mật khẩu',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    obscureText: true,
                    style: const TextStyle(fontSize: 13),
                  ),
                if (!isEdit) const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Vai trò',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13, color: Colors.black),
                  items: const [
                    DropdownMenuItem(value: UserRole.customer, child: Text('Khách hàng')),
                    DropdownMenuItem(value: UserRole.manager, child: Text('Quản lý')),
                    DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
                  ],
                  onChanged: (value) {
                    setState(() => selectedRole = value!);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy', style: TextStyle(fontSize: 12)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || emailController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin!')),
                  );
                  return;
                }

                if (!isEdit && passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng nhập mật khẩu!')),
                  );
                  return;
                }

                final newUser = User(
                  id: isEdit ? user!.id : DateTime.now().millisecondsSinceEpoch.toString(),
                  email: emailController.text,
                  name: nameController.text,
                  role: selectedRole,
                  isBanned: isEdit ? user!.isBanned : false,
                );

                if (isEdit) {
                  await _userRepository.updateUser(newUser);
                } else {
                  await _userRepository.insertUser(newUser, passwordController.text);
                }

                Navigator.pop(context);
                _loadUsers();
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Cập nhật người dùng thành công!' : 'Thêm người dùng thành công!')),
                  );
                }
              },
              child: Text(isEdit ? 'Cập nhật' : 'Thêm', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: Text('Bạn có chắc muốn xóa người dùng "${user.name}"?', 
            style: const TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _userRepository.deleteUser(user.id);
              Navigator.pop(context);
              _loadUsers();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Xóa người dùng thành công!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  String _getRoleText(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Quản lý';
      default:
        return 'Khách hàng';
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.manager:
        return Colors.blue;
      default:
        return Colors.green;
    }
  }
}
