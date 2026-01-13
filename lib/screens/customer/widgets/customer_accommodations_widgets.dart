import 'package:flutter/material.dart';
import '../../../models/tour_template.dart';
import '../../../models/accommodation.dart';

class AccommodationsHeader extends StatelessWidget {
  final TourTemplate tourTemplate;
  final TextEditingController searchController;
  final String selectedType;
  final Function(String) onTypeChanged;

  const AccommodationsHeader({
    super.key,
    required this.tourTemplate,
    required this.searchController,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nơi Ở',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        tourTemplate.name,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên, địa chỉ...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0EA5E9)),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded, color: Colors.grey.shade400),
                          onPressed: () => searchController.clear(),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Tất cả',
                  value: 'all',
                  icon: Icons.home_work_rounded,
                  isSelected: selectedType == 'all',
                  onTap: () => onTypeChanged('all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Khách sạn',
                  value: 'hotel',
                  icon: Icons.hotel_rounded,
                  isSelected: selectedType == 'hotel',
                  onTap: () => onTypeChanged('hotel'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Homestay',
                  value: 'homestay',
                  icon: Icons.home_rounded,
                  isSelected: selectedType == 'homestay',
                  onTap: () => onTypeChanged('homestay'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? const Color(0xFF0EA5E9) : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isSelected ? const Color(0xFF0EA5E9) : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyAccommodationsState extends StatelessWidget {
  final bool hasSearchOrFilter;

  const EmptyAccommodationsState({
    super.key,
    required this.hasSearchOrFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasSearchOrFilter ? Icons.search_off : Icons.hotel_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            hasSearchOrFilter ? 'Không tìm thấy nơi ở' : 'Chưa có nơi ở nào',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          if (hasSearchOrFilter) ...[
            const SizedBox(height: 8),
            Text(
              'Thử tìm kiếm hoặc lọc khác',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
          ],
        ],
      ),
    );
  }
}

class AccommodationsListView extends StatelessWidget {
  final List<Accommodation> accommodations;
  final Future<void> Function() onRefresh;
  final Function(Accommodation) onAccommodationTap;

  const AccommodationsListView({
    super.key,
    required this.accommodations,
    required this.onRefresh,
    required this.onAccommodationTap,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: accommodations.length,
        itemBuilder: (context, index) {
          final accommodation = accommodations[index];
          return AccommodationCard(
            accommodation: accommodation,
            onTap: () => onAccommodationTap(accommodation),
          );
        },
      ),
    );
  }
}

class AccommodationCard extends StatelessWidget {
  final Accommodation accommodation;
  final VoidCallback onTap;

  const AccommodationCard({
    super.key,
    required this.accommodation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0EA5E9).withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        if (accommodation.imageUrls.isNotEmpty)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.1)],
                stops: const [0.7, 1.0],
              ).createShader(bounds),
              blendMode: BlendMode.darken,
              child: Image.network(
                accommodation.imageUrls.first,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholderImage();
                },
              ),
            ),
          )
        else
          _buildPlaceholderImage(),
        
        Positioned(
          top: 12,
          left: 12,
          child: _buildTypeBadge(),
        ),
      ],
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: accommodation.type == 'hotel'
              ? [const Color(0xFF0EA5E9), const Color(0xFF0284C7)]
              : [const Color(0xFF06B6D4), const Color(0xFF0891B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Icon(
        accommodation.type == 'hotel' ? Icons.hotel_rounded : Icons.home_rounded,
        size: 70,
        color: Colors.white70,
      ),
    );
  }

  Widget _buildTypeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: accommodation.type == 'hotel'
              ? [const Color(0xFF0EA5E9), const Color(0xFF0284C7)]
              : [const Color(0xFF06B6D4), const Color(0xFF0891B2)],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: (accommodation.type == 'hotel' ? const Color(0xFF0EA5E9) : const Color(0xFF06B6D4)).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            accommodation.type == 'hotel' ? Icons.hotel_rounded : Icons.home_rounded,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            accommodation.type == 'hotel' ? 'Khách sạn' : 'Homestay',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    final minPrice = _getMinPrice();
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            accommodation.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: Color(0xFF0F172A),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (accommodation.address.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFFEF4444)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    accommodation.address,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giá từ',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${minPrice.toStringAsFixed(0)} VNĐ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Xem chi tiết',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getMinPrice() {
    final prices = [
      accommodation.daySingleRoomPrice,
      accommodation.dayDoubleRoomPrice,
      accommodation.dayTwinRoomPrice,
      accommodation.dayVipSinglePrice,
      accommodation.dayVipDoublePrice,
      accommodation.nightSingleRoomPrice,
      accommodation.nightDoubleRoomPrice,
      accommodation.nightTwinRoomPrice,
      accommodation.nightVipSinglePrice,
      accommodation.nightVipDoublePrice,
    ].where((price) => price > 0);
    
    return prices.isEmpty ? 0 : prices.reduce((a, b) => a < b ? a : b);
  }
}
