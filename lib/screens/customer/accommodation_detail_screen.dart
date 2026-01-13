import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/accommodation.dart';
import 'widgets/accommodation_detail_widgets.dart';

class AccommodationDetailScreen extends StatelessWidget {
  final Accommodation accommodation;

  const AccommodationDetailScreen({super.key, required this.accommodation});

  @override
  Widget build(BuildContext context) {
    return AccommodationDetailView(
      accommodation: accommodation,
      onBackPressed: () => Navigator.pop(context),
      onAddressTap: () => _openGoogleMaps(context),
    );
  }

  Future<void> _openGoogleMaps(BuildContext context) async {
    try {
      String url;

      if (accommodation.latitude != null && accommodation.longitude != null) {
        final geoUri = Uri.parse(
            'geo:${accommodation.latitude},${accommodation.longitude}?q=${accommodation.latitude},${accommodation.longitude}(${Uri.encodeComponent(accommodation.name)})');
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri, mode: LaunchMode.externalApplication);
          return;
        }

        url =
            'https://www.google.com/maps/search/?api=1&query=${accommodation.latitude},${accommodation.longitude}';
      } else {
        final encodedAddress = Uri.encodeComponent(accommodation.address);
        final geoUri = Uri.parse('geo:0,0?q=$encodedAddress');
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri, mode: LaunchMode.externalApplication);
          return;
        }

        url = 'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
      }

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Không thể mở URL: $url';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }
}
