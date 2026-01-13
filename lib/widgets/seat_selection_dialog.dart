import 'package:flutter/material.dart';

class SeatSelectionDialog extends StatefulWidget {
  final int totalSeats;
  final List<int> bookedSeats;
  final int numberOfPeople;
  final Function(List<int>) onSeatsSelected;

  const SeatSelectionDialog({
    super.key,
    required this.totalSeats,
    required this.bookedSeats,
    required this.numberOfPeople,
    required this.onSeatsSelected,
  });

  @override
  State<SeatSelectionDialog> createState() => _SeatSelectionDialogState();
}

class _SeatSelectionDialogState extends State<SeatSelectionDialog> {
  List<int> selectedSeats = [];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600, maxWidth: 400),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Chọn ghế', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Đã chọn: ${selectedSeats.length}/${widget.numberOfPeople} ghế',
              style: const TextStyle(fontSize: 13, color: Colors.blue),
            ),
            const SizedBox(height: 16),
            // Chú thích
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegend(Colors.grey[300]!, 'Trống'),
                _buildLegend(Colors.red, 'Đã đặt'),
                _buildLegend(Colors.blue, 'Đang chọn'),
                _buildLegend(Colors.orange, 'Tài xế'),
              ],
            ),
            const SizedBox(height: 16),
            // Sơ đồ ghế
            Expanded(
              child: SingleChildScrollView(
                child: _buildSeatLayout(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedSeats.length == widget.numberOfPeople
                    ? () {
                        widget.onSeatsSelected(selectedSeats);
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text('Xác nhận chọn ghế'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildSeatLayout() {
    if (widget.totalSeats == 16) {
      return _build16SeatLayout();
    } else if (widget.totalSeats == 29) {
      return _build29SeatLayout();
    } else if (widget.totalSeats == 45) {
      return _build45SeatLayout();
    } else {
      return _buildDefaultLayout();
    }
  }

  Widget _build16SeatLayout() {
    // Layout xe 16 chỗ: 1 tài + 15 hành khách (4 hàng x 4 ghế, hàng đầu 3 ghế)
    return Column(
      children: [
        // Hàng 1: Tài xế và 3 ghế
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSeat(0, isDriver: true),
            const SizedBox(width: 40),
            _buildSeat(1),
            const SizedBox(width: 8),
            _buildSeat(2),
            const SizedBox(width: 8),
            _buildSeat(3),
          ],
        ),
        const SizedBox(height: 8),
        // Hàng 2-4: 4 ghế mỗi hàng
        for (int row = 1; row < 4; row++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int col = 0; col < 4; col++) ...[
                _buildSeat(row * 4 + col),
                if (col < 3) const SizedBox(width: 8),
                if (col == 1) const SizedBox(width: 24), // Lối đi giữa
              ],
            ],
          ),
          if (row < 3) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _build29SeatLayout() {
    // Layout xe 29 chỗ: 1 tài + 28 hành khách
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSeat(0, isDriver: true),
            const SizedBox(width: 40),
            _buildSeat(1),
            const SizedBox(width: 8),
            _buildSeat(2),
            const SizedBox(width: 8),
            _buildSeat(3),
          ],
        ),
        const SizedBox(height: 8),
        for (int row = 1; row < 7; row++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int col = 0; col < 4; col++) ...[
                _buildSeat(row * 4 + col),
                if (col < 3) const SizedBox(width: 8),
                if (col == 1) const SizedBox(width: 24),
              ],
            ],
          ),
          if (row < 6) const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSeat(29),
            const SizedBox(width: 8),
            _buildSeat(30),
            const SizedBox(width: 8),
            _buildSeat(31),
            const SizedBox(width: 8),
            _buildSeat(32),
          ],
        ),
      ],
    );
  }

  Widget _build45SeatLayout() {
    // Layout xe 45 chỗ: 1 tài + 44 hành khách
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSeat(0, isDriver: true),
            const SizedBox(width: 40),
            _buildSeat(1),
            const SizedBox(width: 8),
            _buildSeat(2),
            const SizedBox(width: 8),
            _buildSeat(3),
            const SizedBox(width: 8),
            _buildSeat(4),
          ],
        ),
        const SizedBox(height: 8),
        for (int row = 1; row < 10; row++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int col = 0; col < 5; col++) ...[
                _buildSeat(row * 5 + col - 1),
                if (col < 4) const SizedBox(width: 8),
                if (col == 2) const SizedBox(width: 24),
              ],
            ],
          ),
          if (row < 9) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildDefaultLayout() {
    // Layout mặc định cho số ghế khác
    int columns = 4;
    int rows = (widget.totalSeats / columns).ceil();
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSeat(0, isDriver: true),
          ],
        ),
        const SizedBox(height: 8),
        for (int row = 0; row < rows; row++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int col = 0; col < columns; col++) ...[
                if (row * columns + col + 1 < widget.totalSeats)
                  _buildSeat(row * columns + col + 1),
                if (col < columns - 1) const SizedBox(width: 8),
              ],
            ],
          ),
          if (row < rows - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildSeat(int seatNumber, {bool isDriver = false}) {
    final isBooked = widget.bookedSeats.contains(seatNumber);
    final isSelected = selectedSeats.contains(seatNumber);
    
    Color backgroundColor;
    if (isDriver) {
      backgroundColor = Colors.orange;
    } else if (isBooked) {
      backgroundColor = Colors.red;
    } else if (isSelected) {
      backgroundColor = Colors.blue;
    } else {
      backgroundColor = Colors.grey[300]!;
    }

    return GestureDetector(
      onTap: isDriver || isBooked
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  // Bỏ chọn ghế
                  selectedSeats.remove(seatNumber);
                } else {
                  if (selectedSeats.length < widget.numberOfPeople) {
                    // Chọn ghế mới
                    selectedSeats.add(seatNumber);
                  } else {
                    // Đã đủ số ghế, tự động thay thế ghế đầu tiên
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã chọn đủ ${widget.numberOfPeople} ghế. Click vào ghế đã chọn để bỏ chọn và chọn ghế khác.'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              });
            },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.blue.withOpacity(0.5),
              spreadRadius: 1,
              blurRadius: 4,
            ),
          ] : null,
        ),
        child: Center(
          child: isDriver
              ? const Icon(Icons.airline_seat_recline_normal, size: 20, color: Colors.white)
              : Text(
                  seatNumber.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isBooked || isSelected || isDriver ? Colors.white : Colors.black,
                  ),
                ),
        ),
      ),
    );
  }
}
