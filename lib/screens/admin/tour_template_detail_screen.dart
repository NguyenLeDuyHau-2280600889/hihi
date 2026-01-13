import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/tour_template.dart';
import '../../models/tour.dart';
import '../../database/tour_template_repository.dart';
import '../../database/tour_repository.dart';
import 'tour_reviews_detail_screen.dart';
import 'tour_template_reviews_screen.dart';

class TourTemplateDetailScreen extends StatefulWidget {
  final TourTemplate template;

  const TourTemplateDetailScreen({super.key, required this.template});

  @override
  State<TourTemplateDetailScreen> createState() => _TourTemplateDetailScreenState();
}

class _TourTemplateDetailScreenState extends State<TourTemplateDetailScreen> with SingleTickerProviderStateMixin {
  final TourTemplateRepository _templateRepository = TourTemplateRepository();
  final TourRepository _tourRepository = TourRepository();
  int _selectedImageIndex = 0;
  List<Tour> _activeTrips = [];
  List<Tour> _endedTrips = [];
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTrips();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    final allTrips = await _tourRepository.getToursByTemplateId(widget.template.id);
    final now = DateTime.now();
    
    _activeTrips = allTrips.where((trip) => trip.endDate.isAfter(now)).toList();
    _endedTrips = allTrips.where((trip) => trip.endDate.isBefore(now)).toList();
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.template.name, style: const TextStyle(fontSize: 14)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditTemplateDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmDeleteTemplate(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.tour, size: 16),
                  const SizedBox(width: 4),
                  Text('Đang hoạt động (${_activeTrips.length})', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 16),
                  const SizedBox(width: 4),
                  Text('Đã kết thúc (${_endedTrips.length})', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Hình ảnh tour template
          if (widget.template.imageUrls.isNotEmpty)
            Column(
              children: [
                Stack(
                  children: [
                    Image.network(
                      widget.template.imageUrls[_selectedImageIndex],
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 80),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.template.name,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${_selectedImageIndex + 1}/${widget.template.imageUrls.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.template.imageUrls.length > 1)
                  Container(
                    height: 80,
                    padding: const EdgeInsets.all(8),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.template.imageUrls.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedImageIndex = index;
                            });
                          },
                          child: Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _selectedImageIndex == index ? Colors.blue : Colors.grey,
                                width: _selectedImageIndex == index ? 3 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                widget.template.imageUrls[index],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.broken_image),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          // Thông tin đánh giá
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[100],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Row(
                          children: List.generate(5, (i) => Icon(
                            i < widget.template.averageRating.round() ? Icons.star : Icons.star_border,
                            size: 20,
                            color: Colors.amber,
                          )),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.template.averageRating.toStringAsFixed(1)} (${widget.template.totalReviews} đánh giá)',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TourTemplateReviewsScreen(template: widget.template),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review, size: 16),
                    label: const Text('Xem tất cả đánh giá', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tabs content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTripsList(_activeTrips, isActive: true),
                _buildTripsList(_endedTrips, isActive: false),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTripDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTripsList(List<Tour> trips, {required bool isActive}) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (trips.isEmpty) {
      return Center(
        child: Text(
          isActive 
              ? 'Chưa có chuyến đi nào.\nNhấn nút + để thêm mới.'
              : 'Chưa có chuyến đi nào kết thúc.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTrips,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: trips.length,
        itemBuilder: (context, index) {
          final trip = trips[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _showTripDetailDialog(trip, isActive: isActive),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: trip.imageUrls.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          trip.imageUrls.first,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image),
                            );
                          },
                        ),
                      )
                    : Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.tour),
                      ),
                title: Text(
                  '${trip.departure} → ${trip.destination}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(trip.startDate),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.hotel, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(trip.accommodation, style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${NumberFormat('#,###').format(trip.price)} đ',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: trip.availableSlots > 0 ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${trip.availableSlots}/${trip.totalSeats}',
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 18),
                          SizedBox(width: 8),
                          Text('Xem chi tiết', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'reviews',
                      child: Row(
                        children: [
                          Icon(Icons.rate_review, size: 18, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Xem đánh giá', style: TextStyle(fontSize: 12, color: Colors.orange)),
                        ],
                      ),
                    ),
                    if (isActive) ...[
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Sửa', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Xóa', style: TextStyle(fontSize: 12, color: Colors.red)),
                          ],
                        ),
                      ),
                    ] else ...[
                      const PopupMenuItem(
                        value: 'reactivate',
                        child: Row(
                          children: [
                            Icon(Icons.refresh, size: 18, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Kích hoạt lại', style: TextStyle(fontSize: 12, color: Colors.green)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(Icons.cancel, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Hủy tour', style: TextStyle(fontSize: 12, color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ],
                  onSelected: (value) {
                    if (value == 'view') {
                      _showTripDetailDialog(trip, isActive: isActive);
                    } else if (value == 'reviews') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TourReviewsDetailScreen(tour: trip),
                        ),
                      );
                    } else if (value == 'edit') {
                      _showEditTripDialog(trip);
                    } else if (value == 'delete') {
                      _confirmDeleteTrip(trip);
                    } else if (value == 'reactivate') {
                      _showReactivateTripDialog(trip);
                    } else if (value == 'cancel') {
                      _confirmCancelTrip(trip);
                    }
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditTemplateDialog() {
    final nameController = TextEditingController(text: widget.template.name);
    List<TextEditingController> imageControllers = widget.template.imageUrls
        .map((url) => TextEditingController(text: url))
        .toList();
    
    if (imageControllers.isEmpty) {
      imageControllers = [TextEditingController()];
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Sửa Tour', style: TextStyle(fontSize: 14)),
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
                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final updatedTemplate = TourTemplate(
                  id: widget.template.id,
                  name: nameController.text,
                  imageUrls: imageUrls,
                );

                await _templateRepository.updateTemplate(updatedTemplate);
                Navigator.pop(dialogContext);
                
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cập nhật tour thành công!')),
                  );
                }
              },
              child: const Text('Cập nhật', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteTemplate() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: Text(
          'Bạn có chắc muốn xóa tour "${widget.template.name}"?\nTất cả ${widget.template.totalTrips} chuyến đi sẽ bị xóa.',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _templateRepository.deleteTemplate(widget.template.id);
              Navigator.pop(context);
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xóa tour thành công!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _showAddTripDialog() {
    _showTripDialog(context, null);
  }

  void _showEditTripDialog(Tour trip) {
    _showTripDialog(context, trip);
  }

  void _showTripDetailDialog(Tour trip, {bool isActive = true}) {
    int selectedImageIndex = 0;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (trip.imageUrls.isNotEmpty)
                    Stack(
                      children: [
                        Image.network(
                          trip.imageUrls[selectedImageIndex],
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 200,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported, size: 50),
                            );
                          },
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withOpacity(0.5),
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        if (trip.imageUrls.length > 1)
                          Positioned(
                            bottom: 8,
                            left: 0,
                            right: 0,
                            child: Container(
                              alignment: Alignment.center,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${selectedImageIndex + 1}/${trip.imageUrls.length}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Icon(Icons.tour, size: 60),
                    ),
                  if (trip.imageUrls.length > 1)
                    Container(
                      height: 80,
                      padding: const EdgeInsets.all(8),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: trip.imageUrls.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedImageIndex = index;
                              });
                            },
                            child: Container(
                              width: 80,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: selectedImageIndex == index ? Colors.blue : Colors.grey,
                                  width: selectedImageIndex == index ? 3 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  trip.imageUrls[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.broken_image),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trip.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ...List.generate(5, (i) => Icon(
                              i < trip.averageRating.round() ? Icons.star : Icons.star_border,
                              size: 16,
                              color: Colors.amber,
                            )),
                            const SizedBox(width: 8),
                            Text(
                              '${trip.averageRating.toStringAsFixed(1)} (${trip.totalReviews} đánh giá)',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(trip.description, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.location_on, 'Điểm đi:', trip.departure),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.location_on, 'Điểm đến:', trip.destination),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.hotel, 'Nơi ở:', trip.accommodation),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.calendar_today, 'Khởi hành:', 
                            DateFormat('dd/MM/yyyy HH:mm').format(trip.startDate)),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.calendar_today, 'Kết thúc:', 
                            DateFormat('dd/MM/yyyy HH:mm').format(trip.endDate)),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.directions_bus, 'Xe:', '${trip.totalSeats} chỗ'),
                        const SizedBox(height: 6),
                        _buildInfoRow(Icons.event_seat, 'Chỗ trống:', '${trip.availableSlots}/${trip.totalSeats}'),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.attach_money, size: 18, color: Colors.blue),
                            const SizedBox(width: 8),
                            const Text('Giá: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            Text('${NumberFormat('#,###').format(trip.price)} VND/người', 
                                style: const TextStyle(fontSize: 13, color: Colors.blue, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng', style: TextStyle(fontSize: 12)),
            ),
            if (isActive)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showEditTripDialog(trip);
                },
                child: const Text('Sửa', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDeleteTrip(Tour trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: const Text('Bạn có chắc muốn xóa chuyến đi này?', 
            style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _tourRepository.deleteTour(trip.id);
              Navigator.pop(context);
              _loadTrips();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xóa chuyến đi thành công!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _showTripDialog(BuildContext context, Tour? trip) {
    final isEdit = trip != null;
    final descriptionController = TextEditingController(text: trip?.description ?? '');
    final departureController = TextEditingController(text: trip?.departure ?? '');
    final destinationController = TextEditingController(text: trip?.destination ?? '');
    final accommodationController = TextEditingController(text: trip?.accommodation ?? '');
    final priceController = TextEditingController(text: trip?.price.toString() ?? '');
    final slotsController = TextEditingController(text: trip?.availableSlots.toString() ?? '');
    final seatsController = TextEditingController(text: trip?.totalSeats.toString() ?? '16');
    
    List<TextEditingController> imageControllers = [];
    if (trip != null && trip.imageUrls.isNotEmpty) {
      imageControllers = trip.imageUrls.map((url) => TextEditingController(text: url)).toList();
    } else if (widget.template.imageUrls.isNotEmpty) {
      // Sử dụng hình của template làm mặc định
      imageControllers = widget.template.imageUrls.map((url) => TextEditingController(text: url)).toList();
    } else {
      imageControllers = [TextEditingController()];
    }
    
    DateTime selectedStartDate = trip?.startDate ?? DateTime.now();
    DateTime selectedEndDate = trip?.endDate ?? DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Sửa chuyến đi' : 'Thêm chuyến đi mới', 
              style: const TextStyle(fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                // Hình ảnh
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
                              setDialogState(() {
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
                    setDialogState(() {
                      imageControllers.add(TextEditingController());
                    });
                  },
                  icon: const Icon(Icons.add_photo_alternate, size: 18),
                  label: const Text('Thêm hình', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: departureController,
                  decoration: const InputDecoration(
                    labelText: 'Điểm đi',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destinationController,
                  decoration: const InputDecoration(
                    labelText: 'Điểm đến',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accommodationController,
                  decoration: const InputDecoration(
                    labelText: 'Nơi ở',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedStartDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    
                    if (pickedDate != null && dialogContext.mounted) {
                      final pickedTime = await showTimePicker(
                        context: dialogContext,
                        initialTime: TimeOfDay.fromDateTime(selectedStartDate),
                      );
                      
                      if (pickedTime != null) {
                        setDialogState(() {
                          selectedStartDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      }
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày giờ bắt đầu',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(selectedStartDate),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedEndDate,
                      firstDate: selectedStartDate,
                      lastDate: DateTime(2030),
                    );
                    
                    if (pickedDate != null && dialogContext.mounted) {
                      final pickedTime = await showTimePicker(
                        context: dialogContext,
                        initialTime: TimeOfDay.fromDateTime(selectedEndDate),
                      );
                      
                      if (pickedTime != null) {
                        setDialogState(() {
                          selectedEndDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      }
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày giờ kết thúc',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(selectedEndDate),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'Giá (VND)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: seatsController,
                  decoration: const InputDecoration(
                    labelText: 'Số ghế xe',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      slotsController.text = value;
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: slotsController,
                  decoration: const InputDecoration(
                    labelText: 'Số chỗ trống',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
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
                if (departureController.text.isEmpty ||
                    destinationController.text.isEmpty ||
                    accommodationController.text.isEmpty ||
                    priceController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin!')),
                  );
                  return;
                }

                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final newTrip = Tour(
                  id: isEdit ? trip!.id : DateTime.now().millisecondsSinceEpoch.toString(),
                  templateId: widget.template.id,
                  name: widget.template.name,
                  description: descriptionController.text,
                  departure: departureController.text,
                  destination: destinationController.text,
                  accommodation: accommodationController.text,
                  startDate: selectedStartDate,
                  endDate: selectedEndDate,
                  price: double.tryParse(priceController.text) ?? 0,
                  availableSlots: int.tryParse(slotsController.text) ?? 0,
                  totalSeats: int.tryParse(seatsController.text) ?? 16,
                  imageUrls: imageUrls.isNotEmpty ? imageUrls : widget.template.imageUrls,
                );

                if (isEdit) {
                  await _tourRepository.updateTour(newTrip);
                } else {
                  await _tourRepository.insertTour(newTrip);
                }

                Navigator.pop(dialogContext);
                _loadTrips();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isEdit ? 'Cập nhật chuyến đi thành công!' : 'Thêm chuyến đi thành công!')),
                );
              },
              child: Text(isEdit ? 'Cập nhật' : 'Thêm', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _showReactivateTripDialog(Tour trip) {
    final descriptionController = TextEditingController(text: trip.description);
    final departureController = TextEditingController(text: trip.departure);
    final destinationController = TextEditingController(text: trip.destination);
    final accommodationController = TextEditingController(text: trip.accommodation);
    final priceController = TextEditingController(text: trip.price.toString());
    final slotsController = TextEditingController(text: trip.totalSeats.toString());
    final seatsController = TextEditingController(text: trip.totalSeats.toString());
    
    List<TextEditingController> imageControllers = trip.imageUrls
        .map((url) => TextEditingController(text: url))
        .toList();
    
    DateTime selectedStartDate = DateTime.now();
    DateTime selectedEndDate = DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Kích hoạt lại chuyến đi', style: TextStyle(fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  maxLines: 3,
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
                              setDialogState(() {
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
                    setDialogState(() {
                      imageControllers.add(TextEditingController());
                    });
                  },
                  icon: const Icon(Icons.add_photo_alternate, size: 18),
                  label: const Text('Thêm hình', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: departureController,
                  decoration: const InputDecoration(
                    labelText: 'Điểm đi',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destinationController,
                  decoration: const InputDecoration(
                    labelText: 'Điểm đến',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accommodationController,
                  decoration: const InputDecoration(
                    labelText: 'Nơi ở',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedStartDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    
                    if (pickedDate != null && dialogContext.mounted) {
                      final pickedTime = await showTimePicker(
                        context: dialogContext,
                        initialTime: TimeOfDay.fromDateTime(selectedStartDate),
                      );
                      
                      if (pickedTime != null) {
                        setDialogState(() {
                          selectedStartDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      }
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày giờ bắt đầu',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(selectedStartDate),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedEndDate,
                      firstDate: selectedStartDate,
                      lastDate: DateTime(2030),
                    );
                    
                    if (pickedDate != null && dialogContext.mounted) {
                      final pickedTime = await showTimePicker(
                        context: dialogContext,
                        initialTime: TimeOfDay.fromDateTime(selectedEndDate),
                      );
                      
                      if (pickedTime != null) {
                        setDialogState(() {
                          selectedEndDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      }
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày giờ kết thúc',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(selectedEndDate),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'Giá (VND)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: seatsController,
                  decoration: const InputDecoration(
                    labelText: 'Số ghế xe',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      slotsController.text = value;
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: slotsController,
                  decoration: const InputDecoration(
                    labelText: 'Số chỗ trống',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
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
                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final reactivatedTrip = Tour(
                  id: trip.id,
                  templateId: widget.template.id,
                  name: widget.template.name,
                  description: descriptionController.text,
                  departure: departureController.text,
                  destination: destinationController.text,
                  accommodation: accommodationController.text,
                  startDate: selectedStartDate,
                  endDate: selectedEndDate,
                  price: double.tryParse(priceController.text) ?? 0,
                  availableSlots: int.tryParse(slotsController.text) ?? 0,
                  totalSeats: int.tryParse(seatsController.text) ?? 16,
                  imageUrls: imageUrls.isNotEmpty ? imageUrls : widget.template.imageUrls,
                );

                await _tourRepository.updateTour(reactivatedTrip);
                Navigator.pop(dialogContext);
                _loadTrips();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kích hoạt lại chuyến đi thành công!'), backgroundColor: Colors.green),
                );
              },
              child: const Text('Kích hoạt lại', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmCancelTrip(Tour trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hủy tour', style: TextStyle(fontSize: 14)),
        content: const Text('Bạn có chắc muốn hủy tour này vĩnh viễn?', 
            style: TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _tourRepository.deleteTour(trip.id);
              Navigator.pop(context);
              _loadTrips();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Hủy tour thành công!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hủy tour', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
