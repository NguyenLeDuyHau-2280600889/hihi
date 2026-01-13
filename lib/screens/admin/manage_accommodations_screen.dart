import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/tour_template.dart';
import '../../models/accommodation.dart';
import '../../database/accommodation_repository.dart';

class ManageAccommodationsScreen extends StatefulWidget {
  final TourTemplate tourTemplate;

  const ManageAccommodationsScreen({super.key, required this.tourTemplate});

  @override
  State<ManageAccommodationsScreen> createState() => _ManageAccommodationsScreenState();
}

class _ManageAccommodationsScreenState extends State<ManageAccommodationsScreen> {
  final AccommodationRepository _accommodationRepository = AccommodationRepository();
  List<Accommodation> _accommodations = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAccommodations();
  }

  Future<void> _loadAccommodations() async {
    setState(() => _isLoading = true);
    _accommodations = await _accommodationRepository.getAccommodationsByTourId(widget.tourTemplate.id);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quản lý Nơi Ở', style: TextStyle(fontSize: 14)),
            Text(widget.tourTemplate.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _accommodations.isEmpty
              ? const Center(
                  child: Text('Chưa có nơi ở nào.\nNhấn nút + để thêm.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
                )
              : RefreshIndicator(
                  onRefresh: _loadAccommodations,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _accommodations.length,
                    itemBuilder: (context, index) {
                      final accommodation = _accommodations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          leading: Icon(
                            accommodation.type == 'hotel' ? Icons.hotel : Icons.home,
                            color: accommodation.type == 'hotel' ? Colors.blue : Colors.green,
                          ),
                          title: Text(accommodation.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            accommodation.type == 'hotel' ? 'Khách sạn' : 'Homestay',
                            style: const TextStyle(fontSize: 12),
                          ),
                          children: [
                            if (accommodation.imageUrls.isNotEmpty)
                              SizedBox(
                                height: 120,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  itemCount: accommodation.imageUrls.length,
                                  itemBuilder: (context, imgIndex) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          accommodation.imageUrls[imgIndex],
                                          width: 150,
                                          height: 120,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              width: 150,
                                              height: 120,
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.image_not_supported),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Địa chỉ
                                  if (accommodation.address.isNotEmpty)
                                    InkWell(
                                      onTap: () => _openGoogleMaps(accommodation),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        margin: const EdgeInsets.only(bottom: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.green.shade200),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.location_on, color: Colors.red.shade700, size: 20),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('Địa chỉ:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                                  Text(
                                                    accommodation.address,
                                                    style: const TextStyle(fontSize: 12, color: Colors.blue, decoration: TextDecoration.underline),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Icon(Icons.open_in_new, size: 16, color: Colors.blue),
                                          ],
                                        ),
                                      ),
                                    ),
                                  Text(accommodation.description, style: const TextStyle(fontSize: 12)),
                                  const SizedBox(height: 12),
                                  
                                  // Giá 1 ngày
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text('☀️ Giá 1 ngày:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                            Text(
                                              'Check-in: ${accommodation.dayCheckInTime} - Check-out: ${accommodation.dayCheckOutTime}',
                                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        _buildPriceRow('Phòng đơn', accommodation.daySingleRoomPrice),
                                        _buildPriceRow('Phòng đôi', accommodation.dayDoubleRoomPrice),
                                        _buildPriceRow('Phòng 2 giường', accommodation.dayTwinRoomPrice),
                                        _buildPriceRow('Phòng VIP đơn', accommodation.dayVipSinglePrice),
                                        _buildPriceRow('Phòng VIP đôi', accommodation.dayVipDoublePrice),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  
                                  // Giá 1 đêm
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text('🌙 Giá 1 đêm:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                            Text(
                                              'Check-in: ${accommodation.nightCheckInTime} - Check-out: ${accommodation.nightCheckOutTime}',
                                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        _buildPriceRow('Phòng đơn', accommodation.nightSingleRoomPrice),
                                        _buildPriceRow('Phòng đôi', accommodation.nightDoubleRoomPrice),
                                        _buildPriceRow('Phòng 2 giường', accommodation.nightTwinRoomPrice),
                                        _buildPriceRow('Phòng VIP đơn', accommodation.nightVipSinglePrice),
                                        _buildPriceRow('Phòng VIP đôi', accommodation.nightVipDoublePrice),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _showEditAccommodationDialog(accommodation),
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text('Sửa', style: TextStyle(fontSize: 12)),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _deleteAccommodation(accommodation),
                                        icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                        label: const Text('Xóa', style: TextStyle(fontSize: 12, color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAccommodationDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Mở Google Maps - Cải thiện
  Future<void> _openGoogleMaps(Accommodation accommodation) async {
    try {
      String url;
      
      if (accommodation.latitude != null && accommodation.longitude != null) {
        // Thử mở Google Maps app trước (geo: scheme)
        final geoUri = Uri.parse('geo:${accommodation.latitude},${accommodation.longitude}?q=${accommodation.latitude},${accommodation.longitude}(${Uri.encodeComponent(accommodation.name)})');
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri, mode: LaunchMode.externalApplication);
          return;
        }
        
        // Nếu không mở được, dùng web URL
        url = 'https://www.google.com/maps/search/?api=1&query=${accommodation.latitude},${accommodation.longitude}';
      } else {
        // Nếu chỉ có địa chỉ, tìm kiếm theo địa chỉ
        final encodedAddress = Uri.encodeComponent(accommodation.address);
        
        // Thử mở Google Maps app
        final geoUri = Uri.parse('geo:0,0?q=$encodedAddress');
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri, mode: LaunchMode.externalApplication);
          return;
        }
        
        url = 'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
      }

      // Mở bằng browser
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Không thể mở URL: $url';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  Widget _buildPriceRow(String label, double price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('  • $label:', style: const TextStyle(fontSize: 12)),
          Text('${price.toStringAsFixed(0)} VNĐ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showAddAccommodationDialog() {
    _showAccommodationDialog(null);
  }

  void _showEditAccommodationDialog(Accommodation accommodation) {
    _showAccommodationDialog(accommodation);
  }

  void _showAccommodationDialog(Accommodation? accommodation) {
    final nameController = TextEditingController(text: accommodation?.name ?? '');
    final descriptionController = TextEditingController(text: accommodation?.description ?? '');
    final addressController = TextEditingController(text: accommodation?.address ?? '');
    final latitudeController = TextEditingController(text: accommodation?.latitude?.toString() ?? '');
    final longitudeController = TextEditingController(text: accommodation?.longitude?.toString() ?? '');
    
    // Giá 1 ngày
    final daySinglePriceController = TextEditingController(text: accommodation?.daySingleRoomPrice.toStringAsFixed(0) ?? '');
    final dayDoublePriceController = TextEditingController(text: accommodation?.dayDoubleRoomPrice.toStringAsFixed(0) ?? '');
    final dayTwinPriceController = TextEditingController(text: accommodation?.dayTwinRoomPrice.toStringAsFixed(0) ?? '');
    final dayVipSinglePriceController = TextEditingController(text: accommodation?.dayVipSinglePrice.toStringAsFixed(0) ?? '');
    final dayVipDoublePriceController = TextEditingController(text: accommodation?.dayVipDoublePrice.toStringAsFixed(0) ?? '');
    
    // Giá 1 đêm
    final nightSinglePriceController = TextEditingController(text: accommodation?.nightSingleRoomPrice.toStringAsFixed(0) ?? '');
    final nightDoublePriceController = TextEditingController(text: accommodation?.nightDoubleRoomPrice.toStringAsFixed(0) ?? '');
    final nightTwinPriceController = TextEditingController(text: accommodation?.nightTwinRoomPrice.toStringAsFixed(0) ?? '');
    final nightVipSinglePriceController = TextEditingController(text: accommodation?.nightVipSinglePrice.toStringAsFixed(0) ?? '');
    final nightVipDoublePriceController = TextEditingController(text: accommodation?.nightVipDoublePrice.toStringAsFixed(0) ?? '');
    
    // Thời gian
    final dayCheckInController = TextEditingController(text: accommodation?.dayCheckInTime ?? '08:00');
    final dayCheckOutController = TextEditingController(text: accommodation?.dayCheckOutTime ?? '18:00');
    final nightCheckInController = TextEditingController(text: accommodation?.nightCheckInTime ?? '14:00');
    final nightCheckOutController = TextEditingController(text: accommodation?.nightCheckOutTime ?? '12:00');
    
    String selectedType = accommodation?.type ?? 'hotel';
    List<TextEditingController> imageControllers = accommodation?.imageUrls.isNotEmpty == true
        ? accommodation!.imageUrls.map((url) => TextEditingController(text: url)).toList()
        : [TextEditingController()];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: Text(accommodation == null ? 'Thêm Nơi Ở' : 'Sửa Nơi Ở', style: const TextStyle(fontSize: 14)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên nơi ở',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                const Text('Loại:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Khách sạn', style: TextStyle(fontSize: 12)),
                        value: 'hotel',
                        groupValue: selectedType,
                        onChanged: (value) => setDialogState(() => selectedType = value!),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Homestay', style: TextStyle(fontSize: 12)),
                        value: 'homestay',
                        groupValue: selectedType,
                        onChanged: (value) => setDialogState(() => selectedType = value!),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Địa chỉ
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: Colors.red, size: 18),
                          SizedBox(width: 4),
                          Text('Địa chỉ:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ',
                          hintText: 'VD: 123 Đường ABC, Quận 1, TP.HCM',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      const Text('Tọa độ (Optional - để tìm chính xác hơn):', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: latitudeController,
                              decoration: const InputDecoration(
                                labelText: 'Vĩ độ (Lat)',
                                hintText: '10.762622',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              style: const TextStyle(fontSize: 12),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: longitudeController,
                              decoration: const InputDecoration(
                                labelText: 'Kinh độ (Lng)',
                                hintText: '106.660172',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              style: const TextStyle(fontSize: 12),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 13),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                
                // Giá 1 ngày
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('☀️ Giá 1 ngày (VNĐ):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimeField('Check-in', dayCheckInController),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTimeField('Check-out', dayCheckOutController),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildPriceField('Phòng đơn', daySinglePriceController),
                      _buildPriceField('Phòng đôi', dayDoublePriceController),
                      _buildPriceField('Phòng 2 giường', dayTwinPriceController),
                      _buildPriceField('Phòng VIP đơn', dayVipSinglePriceController),
                      _buildPriceField('Phòng VIP đôi', dayVipDoublePriceController),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Giá 1 đêm
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🌙 Giá 1 đêm (VNĐ):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimeField('Check-in', nightCheckInController),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTimeField('Check-out', nightCheckOutController),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildPriceField('Phòng đơn', nightSinglePriceController),
                      _buildPriceField('Phòng đôi', nightDoublePriceController),
                      _buildPriceField('Phòng 2 giường', nightTwinPriceController),
                      _buildPriceField('Phòng VIP đơn', nightVipSinglePriceController),
                      _buildPriceField('Phòng VIP đôi', nightVipDoublePriceController),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                const Text('Hình ảnh:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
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
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        if (imageControllers.length > 1)
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red, size: 20),
                            onPressed: () => setDialogState(() => imageControllers.removeAt(index)),
                          ),
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => setDialogState(() => imageControllers.add(TextEditingController())),
                  icon: const Icon(Icons.add_photo_alternate, size: 16),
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
                if (nameController.text.isEmpty || descriptionController.text.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin!')),
                    );
                  }
                  return;
                }

                final imageUrls = imageControllers
                    .map((c) => c.text.trim())
                    .where((url) => url.isNotEmpty)
                    .toList();

                final newAccommodation = Accommodation(
                  id: accommodation?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  tourTemplateId: widget.tourTemplate.id,
                  name: nameController.text,
                  type: selectedType,
                  address: addressController.text,
                  latitude: latitudeController.text.isNotEmpty ? double.tryParse(latitudeController.text) : null,
                  longitude: longitudeController.text.isNotEmpty ? double.tryParse(longitudeController.text) : null,
                  daySingleRoomPrice: double.tryParse(daySinglePriceController.text) ?? 0,
                  dayDoubleRoomPrice: double.tryParse(dayDoublePriceController.text) ?? 0,
                  dayTwinRoomPrice: double.tryParse(dayTwinPriceController.text) ?? 0,
                  dayVipSinglePrice: double.tryParse(dayVipSinglePriceController.text) ?? 0,
                  dayVipDoublePrice: double.tryParse(dayVipDoublePriceController.text) ?? 0,
                  nightSingleRoomPrice: double.tryParse(nightSinglePriceController.text) ?? 0,
                  nightDoubleRoomPrice: double.tryParse(nightDoublePriceController.text) ?? 0,
                  nightTwinRoomPrice: double.tryParse(nightTwinPriceController.text) ?? 0,
                  nightVipSinglePrice: double.tryParse(nightVipSinglePriceController.text) ?? 0,
                  nightVipDoublePrice: double.tryParse(nightVipDoublePriceController.text) ?? 0,
                  dayCheckInTime: dayCheckInController.text,
                  dayCheckOutTime: dayCheckOutController.text,
                  nightCheckInTime: nightCheckInController.text,
                  nightCheckOutTime: nightCheckOutController.text,
                  description: descriptionController.text,
                  imageUrls: imageUrls,
                  createdAt: accommodation?.createdAt,
                );

                if (accommodation == null) {
                  await _accommodationRepository.insertAccommodation(newAccommodation);
                } else {
                  await _accommodationRepository.updateAccommodation(newAccommodation);
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                _loadAccommodations();
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(accommodation == null ? 'Thêm nơi ở thành công!' : 'Cập nhật thành công!')),
                  );
                }
              },
              child: Text(accommodation == null ? 'Thêm' : 'Cập nhật', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          suffixText: 'VNĐ',
        ),
        style: const TextStyle(fontSize: 12),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
    );
  }

  Widget _buildTimeField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        suffixIcon: const Icon(Icons.access_time, size: 16),
      ),
      style: const TextStyle(fontSize: 12),
      readOnly: true,
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(
            hour: int.parse(controller.text.split(':')[0]),
            minute: int.parse(controller.text.split(':')[1]),
          ),
        );
        if (time != null) {
          controller.text = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        }
      },
    );
  }

  Future<void> _deleteAccommodation(Accommodation accommodation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 14)),
        content: Text('Bạn có chắc muốn xóa "${accommodation.name}"?', style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _accommodationRepository.deleteAccommodation(accommodation.id);
      _loadAccommodations();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa nơi ở!')),
        );
      }
    }
  }
}
