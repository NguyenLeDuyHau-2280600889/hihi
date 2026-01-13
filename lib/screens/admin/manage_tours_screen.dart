import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/tour_template.dart';
import '../../database/tour_template_repository.dart';
import 'tour_template_detail_screen.dart';

class ManageToursScreen extends StatefulWidget {
  const ManageToursScreen({super.key});

  @override
  State<ManageToursScreen> createState() => _ManageToursScreenState();
}

class _ManageToursScreenState extends State<ManageToursScreen> {
  final TourTemplateRepository _templateRepository = TourTemplateRepository();
  List<TourTemplate> _templates = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);
    _templates = await _templateRepository.getAllTemplates();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Tour', style: TextStyle(fontSize: 14))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _templates.isEmpty
              ? const Center(
                  child: Text('Chưa có tour nào.\nNhấn nút + để thêm tour mới.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
                )
              : RefreshIndicator(
                  onRefresh: _loadTemplates,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                      final template = _templates[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TourTemplateDetailScreen(template: template),
                              ),
                            );
                            _loadTemplates();
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (template.imageUrls.isNotEmpty)
                                Stack(
                                  children: [
                                    Image.network(
                                      template.imageUrls.first,
                                      width: double.infinity,
                                      height: 140,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: double.infinity,
                                          height: 140,
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.image_not_supported, size: 40),
                                        );
                                      },
                                    ),
                                    if (template.imageUrls.length > 1)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.6),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.photo_library, color: Colors.white, size: 12),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${template.imageUrls.length}',
                                                style: const TextStyle(color: Colors.white, fontSize: 10),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                              else
                                Container(
                                  width: double.infinity,
                                  height: 140,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.tour, size: 50),
                                ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        template.name,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          ...List.generate(5, (i) => Icon(
                                            i < template.averageRating.round() ? Icons.star : Icons.star_border,
                                            size: 12,
                                            color: Colors.amber,
                                          )),
                                          const SizedBox(width: 4),
                                          Text(
                                            template.averageRating.toStringAsFixed(1),
                                            style: const TextStyle(fontSize: 10),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade100,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${template.totalTrips} chuyến đi',
                                          style: const TextStyle(fontSize: 10, color: Colors.blue),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTemplateDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTemplateDialog() {
    final nameController = TextEditingController();
    List<TextEditingController> imageControllers = [TextEditingController()];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Thêm Tour Mới', style: TextStyle(fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên tour',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                ...imageControllers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final controller = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: InputDecoration(
                              labelText: 'URL hình ${index + 1}',
                              hintText: 'https://example.com/image.jpg',
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        if (imageControllers.length > 1)
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                imageControllers.removeAt(index);
                              });
                            },
                          ),
                      ],
                    ),
                  );
                }).toList(),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      imageControllers.add(TextEditingController());
                    });
                  },
                  icon: const Icon(Icons.add_photo_alternate, size: 18),
                  label: const Text('Thêm hình', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy', style: TextStyle(fontSize: 12)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng nhập tên tour!')),
                  );
                  return;
                }

                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final template = TourTemplate(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  imageUrls: imageUrls,
                );

                await _templateRepository.insertTemplate(template);
                Navigator.pop(dialogContext);
                _loadTemplates();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thêm tour thành công!')),
                );
              },
              child: const Text('Thêm', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
