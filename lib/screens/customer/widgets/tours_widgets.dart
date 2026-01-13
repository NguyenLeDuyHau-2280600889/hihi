import 'package:flutter/material.dart';
import '../../../models/tour_template.dart';
import '../../../l10n/app_localizations.dart';

class ToursAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AppLocalizations localizations;

  const ToursAppBar({super.key, required this.localizations});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tour_rounded, size: 28, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.translate('tour'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  localizations.isVietnamese 
                      ? 'Khám phá hành trình tuyệt vời'
                      : 'Discover amazing journeys',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 90,
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(90);
}

class ToursSearchBar extends StatelessWidget {
  final TextEditingController controller; // từ _searchController
  final Function(String) onChanged; // từ _handleSearch
  final AppLocalizations localizations;

  const ToursSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: controller, // gọi _searchController
          onChanged: onChanged, // gọi _handleSearch
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: localizations.isVietnamese 
                ? 'Tìm kiếm tour...'
                : 'Search tours...',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 15,
            ),
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0EA5E9), size: 24),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: Colors.grey[400]),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    );
  }
}

class EmptyToursState extends StatelessWidget {
  final AppLocalizations localizations;

  const EmptyToursState({super.key, required this.localizations});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.explore_outlined,
              size: 70,
              color: const Color(0xFF0EA5E9).withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Không tìm thấy tour',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localizations.isVietnamese 
                ? 'Thử tìm kiếm với từ khóa khác' 
                : 'Try different keywords',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class ToursGridView extends StatelessWidget {
  final List<TourTemplate> templates; // từ _filteredTemplates
  final Map<String, int> availableTripsCount; // từ _availableTripsCount
  final Future<void> Function() onRefresh; // từ _loadTemplates
  final Function(TourTemplate) onTourTap; // từ _handleTourTap
  final AppLocalizations localizations;

  const ToursGridView({
    super.key,
    required this.templates,
    required this.availableTripsCount,
    required this.onRefresh,
    required this.onTourTap,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh, // gọi _loadTemplates
      color: const Color(0xFF0EA5E9),
      strokeWidth: 2.5,
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.73,
        ),
        itemCount: templates.length,
        itemBuilder: (context, index) {
          final template = templates[index];
          return TourCard(
            template: template,
            availableTrips: availableTripsCount[template.id] ?? 0,
            onTap: () => onTourTap(template), // gọi _handleTourTap
            localizations: localizations,
          );
        },
      ),
    );
  }
}

class TourCard extends StatelessWidget {
  final TourTemplate template;
  final int availableTrips;
  final VoidCallback onTap;
  final AppLocalizations localizations;

  const TourCard({
    super.key,
    required this.template,
    required this.availableTrips,
    required this.onTap,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0EA5E9).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(),
              Expanded(child: _buildInfo()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: template.imageUrls.isNotEmpty
              ? ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.15)],
                    stops: const [0.6, 1.0],
                  ).createShader(bounds),
                  blendMode: BlendMode.darken,
                  child: Image.network(
                    template.imageUrls.first,
                    width: double.infinity,
                    height: 145,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage();
                    },
                  ),
                )
              : _buildPlaceholderImage(),
        ),
        // Image count badge
        if (template.imageUrls.length > 1)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.collections_rounded, size: 13, color: Color(0xFF0EA5E9)),
                  const SizedBox(width: 4),
                  Text(
                    '${template.imageUrls.length}',
                    style: const TextStyle(
                      color: Color(0xFF0EA5E9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Available trips badge
        if (availableTrips > 0)
          Positioned(
            bottom: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_available_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 5),
                  Text(
                    '$availableTrips',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: 145,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.tour_rounded, size: 52, color: Colors.white70),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            template.name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.3,
              color: Color(0xFF0F172A),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          // Rating
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
              const SizedBox(width: 4),
              Text(
                template.averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '(${template.totalReviews})',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ToursBody extends StatelessWidget {
  final TextEditingController searchController; // từ _searchController
  final Function(String) onSearchChanged; // từ _handleSearch
  final bool isLoading; // từ _isLoading
  final List<TourTemplate> filteredTemplates; // từ _filteredTemplates
  final Map<String, int> availableTripsCount; // từ _availableTripsCount
  final Future<void> Function() onRefresh; // từ _loadTemplates
  final Function(TourTemplate) onTourTap; // từ _handleTourTap
  final AppLocalizations localizations;

  const ToursBody({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.isLoading,
    required this.filteredTemplates,
    required this.availableTripsCount,
    required this.onRefresh,
    required this.onTourTap,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ToursSearchBar(
          controller: searchController,
          onChanged: onSearchChanged,
          localizations: localizations,
        ),
        Expanded(
          child: isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                        color: Color(0xFF0EA5E9),
                        strokeWidth: 3,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        localizations.isVietnamese ? 'Đang tải...' : 'Loading...',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : filteredTemplates.isEmpty
                  ? EmptyToursState(localizations: localizations)
                  : ToursGridView(
                      templates: filteredTemplates,
                      availableTripsCount: availableTripsCount,
                      onRefresh: onRefresh,
                      onTourTap: onTourTap,
                      localizations: localizations,
                    ),
        ),
      ],
    );
  }
}

class ToursScaffold extends StatelessWidget {
  final TextEditingController searchController; // từ _searchController
  final Function(String) onSearchChanged; // từ _handleSearch
  final bool isLoading; // từ _isLoading
  final List<TourTemplate> filteredTemplates; // từ _filteredTemplates
  final Map<String, int> availableTripsCount; // từ _availableTripsCount
  final Future<void> Function() onRefresh; // từ _loadTemplates
  final Function(TourTemplate) onTourTap; // từ _handleTourTap
  final AppLocalizations localizations;

  const ToursScaffold({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.isLoading,
    required this.filteredTemplates,
    required this.availableTripsCount,
    required this.onRefresh,
    required this.onTourTap,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: ToursAppBar(localizations: localizations),
      body: ToursBody(
        searchController: searchController,
        onSearchChanged: onSearchChanged,
        isLoading: isLoading,
        filteredTemplates: filteredTemplates,
        availableTripsCount: availableTripsCount,
        onRefresh: onRefresh,
        onTourTap: onTourTap,
        localizations: localizations,
      ),
    );
  }
}
