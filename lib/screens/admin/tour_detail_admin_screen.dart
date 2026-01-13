import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/tour.dart';
import '../../database/tour_repository.dart';

class TourDetailAdminScreen extends StatefulWidget {
  final Tour? tour;

  const TourDetailAdminScreen({super.key, this.tour});

  @override
  State<TourDetailAdminScreen> createState() => _TourDetailAdminScreenState();
}

class _TourDetailAdminScreenState extends State<TourDetailAdminScreen> {
  final TourRepository _tourRepository = TourRepository();
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.tour != null;
    final tour = widget.tour;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Chi tiết Tour' : 'Thêm Tour', style: const TextStyle(fontSize: 14)),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditDialog(context, tour!),
            ),
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context, tour!),
            ),
        ],
      ),
      body: isEdit
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hình ảnh chính
                  if (tour!.imageUrls.isNotEmpty)
                    Stack(
                      children: [
                        Image.network(
                          tour.imageUrls[_selectedImageIndex],
                          width: double.infinity,
                          height: 300,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 300,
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
                            child: Text(
                              '${_selectedImageIndex + 1}/${tour.imageUrls.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  // Danh sách hình nhỏ
                  if (tour.imageUrls.length > 1)
                    Container(
                      height: 80,
                      padding: const EdgeInsets.all(8),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: tour.imageUrls.length,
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
                                  tour.imageUrls[index],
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
                        Text(tour.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        // Đánh giá
                        Row(
                          children: [
                            ...List.generate(5, (i) => Icon(
                              i < tour.averageRating.round() ? Icons.star : Icons.star_border,
                              size: 20,
                              color: Colors.amber,
                            )),
                            const SizedBox(width: 8),
                            Text(
                              '${tour.averageRating.toStringAsFixed(1)} (${tour.totalReviews} đánh giá)',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(tour.description, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.location_on, 'Điểm đi:', tour.departure),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.location_on, 'Điểm đến:', tour.destination),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.hotel, 'Nơi ở:', tour.accommodation),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.calendar_today, 'Khởi hành:', 
                            DateFormat('dd/MM/yyyy HH:mm').format(tour.startDate)),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.calendar_today, 'Kết thúc:', 
                            DateFormat('dd/MM/yyyy HH:mm').format(tour.endDate)),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.directions_bus, 'Xe:', '${tour.totalSeats} chỗ'),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.event_seat, 'Chỗ trống:', '${tour.availableSlots} chỗ'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.attach_money, size: 20, color: Colors.blue),
                            const SizedBox(width: 8),
                            const Text('Giá: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            Text('${NumberFormat('#,###').format(tour.price)} VND/người', 
                                style: const TextStyle(fontSize: 13, color: Colors.blue, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: ElevatedButton.icon(
                onPressed: () => _showEditDialog(context, null),
                icon: const Icon(Icons.add),
                label: const Text('Thêm Tour Mới'),
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(width: 4),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  void _showEditDialog(BuildContext context, Tour? tour) {
    final isEdit = tour != null;
    final nameController = TextEditingController(text: tour?.name ?? '');
    final descriptionController = TextEditingController(text: tour?.description ?? '');
    final departureController = TextEditingController(text: tour?.departure ?? '');
    final destinationController = TextEditingController(text: tour?.destination ?? '');
    final accommodationController = TextEditingController(text: tour?.accommodation ?? '');
    final priceController = TextEditingController(text: tour?.price.toString() ?? '');
    final slotsController = TextEditingController(text: tour?.availableSlots.toString() ?? '');
    final seatsController = TextEditingController(text: tour?.totalSeats.toString() ?? '16');
    
    List<TextEditingController> imageControllers = [];
    if (tour != null && tour.imageUrls.isNotEmpty) {
      imageControllers = tour.imageUrls.map((url) => TextEditingController(text: url)).toList();
    } else {
      imageControllers = [TextEditingController()];
    }
    
    DateTime selectedStartDate = tour?.startDate ?? DateTime.now();
    DateTime selectedEndDate = tour?.endDate ?? DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (statefulContext, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Sửa tour' : 'Thêm tour mới', style: const TextStyle(fontSize: 14)),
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
                    hintText: 'Khách sạn, resort...',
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
                    hintText: '16, 29, 45...',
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
                    labelText: 'Số chỗ còn trống',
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
                if (nameController.text.isEmpty ||
                    departureController.text.isEmpty ||
                    destinationController.text.isEmpty ||
                    accommodationController.text.isEmpty ||
                    priceController.text.isEmpty ||
                    seatsController.text.isEmpty ||
                    slotsController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin!')),
                  );
                  return;
                }

                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final newTour = Tour(
                  id: isEdit ? tour!.id : DateTime.now().millisecondsSinceEpoch.toString(),
                  templateId: isEdit ? tour!.templateId : '',
                  name: nameController.text,
                  description: descriptionController.text,
                  departure: departureController.text,
                  destination: destinationController.text,
                  accommodation: accommodationController.text,
                  startDate: selectedStartDate,
                  endDate: selectedEndDate,
                  price: double.tryParse(priceController.text) ?? 0,
                  availableSlots: int.tryParse(slotsController.text) ?? 0,
                  totalSeats: int.tryParse(seatsController.text) ?? 16,
                  imageUrls: imageUrls,
                );

                if (isEdit) {
                  await _tourRepository.updateTour(newTour);
                } else {
                  await _tourRepository.insertTour(newTour);
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                
                if (context.mounted) {
                  if (!isEdit) {
                    Navigator.pop(context);
                  } else {
                    setState(() {});
                  }
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Cập nhật tour thành công!' : 'Thêm tour thành công!')),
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

  void _confirmDelete(BuildContext context, Tour tour) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: Text('Bạn có chắc muốn xóa tour "${tour.name}"?', style: const TextStyle(fontSize: 12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _tourRepository.deleteTour(tour.id);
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
}
