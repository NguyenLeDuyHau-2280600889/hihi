import 'package:flutter/material.dart';
import '../../../models/accommodation.dart';

// Main View Widget
class AccommodationDetailView extends StatelessWidget {
  final Accommodation accommodation;
  final VoidCallback onBackPressed;
  final VoidCallback onAddressTap;

  const AccommodationDetailView({
    super.key,
    required this.accommodation,
    required this.onBackPressed,
    required this.onAddressTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          AccommodationAppBar(
            accommodation: accommodation,
            onBackPressed: onBackPressed,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                AccommodationHeader(
                  accommodation: accommodation,
                  onAddressTap: onAddressTap,
                ),
                AccommodationDescription(description: accommodation.description),
                const SizedBox(height: 16),
                PriceSection(
                  title: 'Giá 1 ngày',
                  icon: Icons.wb_sunny_outlined,
                  checkIn: accommodation.dayCheckInTime,
                  checkOut: accommodation.dayCheckOutTime,
                  prices: {
                    'Phòng đơn': accommodation.daySingleRoomPrice,
                    'Phòng đôi': accommodation.dayDoubleRoomPrice,
                    'Phòng 2 giường': accommodation.dayTwinRoomPrice,
                    'Phòng VIP đơn': accommodation.dayVipSinglePrice,
                    'Phòng VIP đôi': accommodation.dayVipDoublePrice,
                  },
                  color: Colors.orange,
                ),
                const SizedBox(height: 16),
                PriceSection(
                  title: 'Giá 1 đêm',
                  icon: Icons.nightlight_outlined,
                  checkIn: accommodation.nightCheckInTime,
                  checkOut: accommodation.nightCheckOutTime,
                  prices: {
                    'Phòng đơn': accommodation.nightSingleRoomPrice,
                    'Phòng đôi': accommodation.nightDoubleRoomPrice,
                    'Phòng 2 giường': accommodation.nightTwinRoomPrice,
                    'Phòng VIP đơn': accommodation.nightVipSinglePrice,
                    'Phòng VIP đôi': accommodation.nightVipDoublePrice,
                  },
                  color: Colors.indigo,
                ),
                ImageGallery(imageUrls: accommodation.imageUrls),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// AppBar Widget
class AccommodationAppBar extends StatelessWidget {
  final Accommodation accommodation;
  final VoidCallback onBackPressed;

  const AccommodationAppBar({
    super.key,
    required this.accommodation,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: onBackPressed,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            AccommodationImageBackground(accommodation: accommodation),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Image Background Widget
class AccommodationImageBackground extends StatelessWidget {
  final Accommodation accommodation;

  const AccommodationImageBackground({super.key, required this.accommodation});

  @override
  Widget build(BuildContext context) {
    if (accommodation.imageUrls.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: accommodation.type == 'hotel'
                ? [Colors.blue[300]!, Colors.blue[100]!]
                : [Colors.green[300]!, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          accommodation.type == 'hotel' ? Icons.hotel : Icons.home,
          size: 80,
          color: Colors.white.withOpacity(0.8),
        ),
      );
    }

    return PageView.builder(
      itemCount: accommodation.imageUrls.length,
      itemBuilder: (context, index) {
        return Image.network(
          accommodation.imageUrls[index],
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: Icon(Icons.image_not_supported,
                  size: 60, color: Colors.grey[400]),
            );
          },
        );
      },
    );
  }
}

// Header Widget
class AccommodationHeader extends StatelessWidget {
  final Accommodation accommodation;
  final VoidCallback onAddressTap;

  const AccommodationHeader({
    super.key,
    required this.accommodation,
    required this.onAddressTap,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccommodationTypeChip(type: accommodation.type),
          const SizedBox(height: 12),
          Text(
            accommodation.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (accommodation.address.isNotEmpty) ...[
            const SizedBox(height: 12),
            AddressButton(
              address: accommodation.address,
              onTap: onAddressTap,
            ),
          ],
        ],
      ),
    );
  }
}

// Address Button Widget
class AddressButton extends StatelessWidget {
  final String address;
  final VoidCallback onTap;

  const AddressButton({
    super.key,
    required this.address,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(Icons.location_on_outlined, color: Colors.grey[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                address,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }
}

// Description Widget
class AccommodationDescription extends StatelessWidget {
  final String description;

  const AccommodationDescription({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mô tả',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

// Type Chip Widget
class AccommodationTypeChip extends StatelessWidget {
  final String type;

  const AccommodationTypeChip({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isHotel = type == 'hotel';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isHotel ? Colors.blue[50] : Colors.green[50],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isHotel ? Icons.hotel : Icons.home,
            size: 16,
            color: isHotel ? Colors.blue[700] : Colors.green[700],
          ),
          const SizedBox(width: 6),
          Text(
            isHotel ? 'Khách sạn' : 'Homestay',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isHotel ? Colors.blue[700] : Colors.green[700],
            ),
          ),
        ],
      ),
    );
  }
}

// Info Card Widget
class InfoCard extends StatelessWidget {
  final Widget child;

  const InfoCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
      child: child,
    );
  }
}

// Price Section Widget
class PriceSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final String checkIn;
  final String checkOut;
  final Map<String, double> prices;
  final Color color;

  const PriceSection({
    super.key,
    required this.title,
    required this.icon,
    required this.checkIn,
    required this.checkOut,
    required this.prices,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final availablePrices = prices.entries.where((e) => e.value > 0).toList();
    if (availablePrices.isEmpty) return const SizedBox.shrink();

    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 6),
              Text(
                '$checkIn - $checkOut',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...availablePrices.map((entry) => _PriceItem(
                label: entry.key,
                price: entry.value,
                color: color,
              )),
        ],
      ),
    );
  }
}

// Price Item Widget
class _PriceItem extends StatelessWidget {
  final String label;
  final double price;
  final Color color;

  const _PriceItem({
    required this.label,
    required this.price,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[800])),
          Text(
            '${price.toStringAsFixed(0).replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (m) => '${m[1]},',
                )} ₫',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Image Gallery Widget
class ImageGallery extends StatelessWidget {
  final List<String> imageUrls;

  const ImageGallery({super.key, required this.imageUrls});

  @override
  Widget build(BuildContext context) {
    if (imageUrls.length <= 1) return const SizedBox.shrink();

    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hình ảnh',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: imageUrls.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imageUrls[index],
                      width: 140,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 140,
                          height: 100,
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
