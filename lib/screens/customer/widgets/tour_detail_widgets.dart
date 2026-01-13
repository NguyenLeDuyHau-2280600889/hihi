import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/tour.dart';

class TourImageGallery extends StatelessWidget {
  final List<String> imageUrls;
  final int selectedIndex;
  final Function(int) onImageSelected;

  const TourImageGallery({
    super.key,
    required this.imageUrls,
    required this.selectedIndex,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrls.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        Image.network(
          imageUrls[selectedIndex],
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.grey.shade200, Colors.grey.shade400],
                ),
              ),
              child: const Icon(Icons.image_not_supported, size: 50, color: Colors.white),
            );
          },
        ),
        Container(
          width: double.infinity,
          height: 250,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.3),
              ],
            ),
          ),
        ),
        if (imageUrls.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imageUrls.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => onImageSelected(index),
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selectedIndex == index ? Colors.white : Colors.white.withOpacity(0.5),
                          width: selectedIndex == index ? 3 : 2,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: selectedIndex == index
                            ? [BoxShadow(color: Colors.white.withOpacity(0.6), blurRadius: 8)]
                            : [],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.network(
                          imageUrls[index],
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
          ),
      ],
    );
  }
}

class TourBasicInfo extends StatelessWidget {
  final Tour tour;

  const TourBasicInfo({super.key, required this.tour});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tour.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              ...List.generate(5, (i) => Icon(
                i < tour.averageRating.round() ? Icons.star : Icons.star_border,
                size: 18,
                color: Colors.amber.shade600,
              )),
              const SizedBox(width: 8),
              Text(
                '${tour.averageRating.toStringAsFixed(1)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                ' (${tour.totalReviews} đánh giá)',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(tour.description, style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.5)),
        ],
      ),
    );
  }
}

class TourDetailInfo extends StatelessWidget {
  final Tour tour;

  const TourDetailInfo({super.key, required this.tour});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _InfoRow(icon: Icons.location_on_outlined, label: 'Điểm đi', value: tour.departure, color: Colors.green),
          const Divider(height: 24),
          _InfoRow(icon: Icons.flag_outlined, label: 'Điểm đến', value: tour.destination, color: Colors.red),
          const Divider(height: 24),
          _InfoRow(icon: Icons.hotel_outlined, label: 'Nơi ở', value: tour.accommodation, color: Colors.purple),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Khởi hành',
            value: DateFormat('dd/MM/yyyy HH:mm').format(tour.startDate),
            color: Colors.blue,
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.event_outlined,
            label: 'Kết thúc',
            value: DateFormat('dd/MM/yyyy HH:mm').format(tour.endDate),
            color: Colors.orange,
          ),
          const Divider(height: 24),
          _InfoRow(icon: Icons.directions_bus_outlined, label: 'Tổng số ghế', value: '${tour.totalSeats} chỗ', color: Colors.indigo),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.event_seat_outlined,
            label: 'Chỗ trống',
            value: '${tour.availableSlots} chỗ',
            color: tour.availableSlots > 0 ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 22, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

class TourPriceCard extends StatelessWidget {
  final Tour tour;

  const TourPriceCard({super.key, required this.tour});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Giá vé', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
              const SizedBox(height: 4),
              Text(
                '${NumberFormat('#,###').format(tour.price)} đ',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
              ),
              Text('/ người', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
          Icon(Icons.attach_money, size: 50, color: Colors.blue.shade300),
        ],
      ),
    );
  }
}

class BookNowButton extends StatelessWidget {
  final bool isAvailable;
  final VoidCallback onPressed;

  const BookNowButton({
    super.key,
    required this.isAvailable,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: isAvailable ? onPressed : null,
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 4,
            shadowColor: Colors.blue.withOpacity(0.5),
            padding: EdgeInsets.zero,
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: isAvailable
                  ? LinearGradient(
                      colors: [Colors.blue.shade600, Colors.blue.shade400],
                    )
                  : null,
              color: isAvailable ? null : Colors.grey,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isAvailable ? Icons.book_online : Icons.block, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    isAvailable ? 'Đặt vé ngay' : 'Hết chỗ',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NumberOfTicketsDialog extends StatefulWidget {
  final int maxTickets;

  const NumberOfTicketsDialog({super.key, required this.maxTickets});

  @override
  State<NumberOfTicketsDialog> createState() => _NumberOfTicketsDialogState();
}

class _NumberOfTicketsDialogState extends State<NumberOfTicketsDialog> {
  int numberOfTickets = 1;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Số lượng vé', style: TextStyle(fontSize: 14)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Bạn muốn đặt bao nhiêu vé?', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 32),
                color: Colors.red,
                onPressed: numberOfTickets > 1
                    ? () => setState(() => numberOfTickets--)
                    : null,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: Text(
                  '$numberOfTickets',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 32),
                color: Colors.green,
                onPressed: numberOfTickets < widget.maxTickets
                    ? () => setState(() => numberOfTickets++)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tối đa: ${widget.maxTickets} vé',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy', style: TextStyle(fontSize: 12)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, numberOfTickets),
          child: const Text('Tiếp tục', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class BookingInfoDialog extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final int numberOfTickets;
  final List<int> selectedSeats;
  final double ticketPrice;
  final VoidCallback onSelectSeats;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const BookingInfoDialog({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.numberOfTickets,
    required this.selectedSeats,
    required this.ticketPrice,
    required this.onSelectSeats,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Đặt $numberOfTickets vé', style: const TextStyle(fontSize: 14)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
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
                      const Text('Số vé:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('$numberOfTickets vé', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ghế đã chọn:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        '${selectedSeats.length}/$numberOfTickets',
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedSeats.length == numberOfTickets ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onSelectSeats,
                icon: const Icon(Icons.event_seat, size: 18),
                label: Text(
                  selectedSeats.isEmpty
                      ? 'Chọn $numberOfTickets ghế'
                      : 'Ghế: ${selectedSeats.join(", ")}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            if (selectedSeats.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    const Text('Ghế đã chọn:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: selectedSeats.map((seat) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          seat.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )).toList(),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '(Click vào ghế để đổi ghế khác)',
                      style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Thông tin thanh toán:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Số vé: $numberOfTickets', style: const TextStyle(fontSize: 11)),
                  Text(
                    'Đơn giá: ${NumberFormat('#,###').format(ticketPrice)} VND',
                    style: const TextStyle(fontSize: 11),
                  ),
                  const Divider(),
                  Text(
                    'Tổng tiền: ${NumberFormat('#,###').format(ticketPrice * numberOfTickets)} VND',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: const Text('Hủy', style: TextStyle(fontSize: 12)),
        ),
        ElevatedButton(
          onPressed: selectedSeats.length == numberOfTickets ? onConfirm : null,
          child: const Text('Xác nhận đặt vé', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class TourDetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TourDetailAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Chi tiết Tour', style: TextStyle(fontSize: 14)),
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade600, Colors.blue.shade400],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class TourDetailBody extends StatelessWidget {
  final Tour tour;
  final int selectedImageIndex;
  final Function(int) onImageSelected;
  final VoidCallback onBookNow;

  const TourDetailBody({
    super.key,
    required this.tour,
    required this.selectedImageIndex,
    required this.onImageSelected,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const TourDetailAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TourImageGallery(
              imageUrls: tour.imageUrls,
              selectedIndex: selectedImageIndex,
              onImageSelected: onImageSelected,
            ),
            TourBasicInfo(tour: tour),
            const SizedBox(height: 8),
            TourDetailInfo(tour: tour),
            const SizedBox(height: 16),
            TourPriceCard(tour: tour),
            const SizedBox(height: 20),
            BookNowButton(
              isAvailable: tour.availableSlots > 0,
              onPressed: onBookNow,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
