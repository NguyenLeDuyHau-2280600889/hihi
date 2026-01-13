import 'package:flutter/material.dart';

class ManageChatGroupsScreen extends StatelessWidget {
  const ManageChatGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Nhóm chat', style: TextStyle(fontSize: 14))),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 0, // Không có dữ liệu ảo
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: const CircleAvatar(
                radius: 20,
                child: Icon(Icons.group, size: 20),
              ),
              title: const Text('Tên nhóm', style: TextStyle(fontSize: 13)),
              subtitle: const Text('Tour - Số thành viên - Ngày tạo', style: TextStyle(fontSize: 11)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility, size: 20),
                    onPressed: () {
                      _showGroupDetails(context);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () {
                      _confirmDelete(context);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showGroupDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chi tiết nhóm chat', style: TextStyle(fontSize: 14)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tên nhóm:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('Thông tin tên nhóm', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              const Text('Tour:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('Thông tin tour', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              const Text('Ngày tạo:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('DD/MM/YYYY', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              const Text('Thành viên:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('Danh sách thành viên', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              const Text('Số tin nhắn:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('X tin nhắn', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: const Text('Bạn có chắc muốn xóa nhóm chat này?', style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement delete
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
