class Accommodation {
  final String id;
  final String tourTemplateId;
  final String name;
  final String type; // 'hotel' hoặc 'homestay'
  final String address; // Địa chỉ
  final double? latitude; // Vĩ độ (optional)
  final double? longitude; // Kinh độ (optional)
  
  // Giá 1 ngày
  final double daySingleRoomPrice;
  final double dayDoubleRoomPrice;
  final double dayTwinRoomPrice;
  final double dayVipSinglePrice;
  final double dayVipDoublePrice;
  
  // Giá 1 đêm
  final double nightSingleRoomPrice;
  final double nightDoubleRoomPrice;
  final double nightTwinRoomPrice;
  final double nightVipSinglePrice;
  final double nightVipDoublePrice;
  
  // Thời gian check-in/out
  final String dayCheckInTime;
  final String dayCheckOutTime;
  final String nightCheckInTime;
  final String nightCheckOutTime;
  
  final String description;
  final List<String> imageUrls;
  final DateTime createdAt;

  Accommodation({
    required this.id,
    required this.tourTemplateId,
    required this.name,
    required this.type,
    this.address = '',
    this.latitude,
    this.longitude,
    required this.daySingleRoomPrice,
    required this.dayDoubleRoomPrice,
    required this.dayTwinRoomPrice,
    required this.dayVipSinglePrice,
    required this.dayVipDoublePrice,
    required this.nightSingleRoomPrice,
    required this.nightDoubleRoomPrice,
    required this.nightTwinRoomPrice,
    required this.nightVipSinglePrice,
    required this.nightVipDoublePrice,
    this.dayCheckInTime = '08:00',
    this.dayCheckOutTime = '18:00',
    this.nightCheckInTime = '14:00',
    this.nightCheckOutTime = '12:00',
    required this.description,
    this.imageUrls = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tourTemplateId': tourTemplateId,
      'name': name,
      'type': type,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'daySingleRoomPrice': daySingleRoomPrice,
      'dayDoubleRoomPrice': dayDoubleRoomPrice,
      'dayTwinRoomPrice': dayTwinRoomPrice,
      'dayVipSinglePrice': dayVipSinglePrice,
      'dayVipDoublePrice': dayVipDoublePrice,
      'nightSingleRoomPrice': nightSingleRoomPrice,
      'nightDoubleRoomPrice': nightDoubleRoomPrice,
      'nightTwinRoomPrice': nightTwinRoomPrice,
      'nightVipSinglePrice': nightVipSinglePrice,
      'nightVipDoublePrice': nightVipDoublePrice,
      'dayCheckInTime': dayCheckInTime,
      'dayCheckOutTime': dayCheckOutTime,
      'nightCheckInTime': nightCheckInTime,
      'nightCheckOutTime': nightCheckOutTime,
      'description': description,
      'imageUrls': imageUrls.join(','),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Accommodation.fromMap(Map<String, dynamic> map) {
    return Accommodation(
      id: map['id'] as String,
      tourTemplateId: map['tourTemplateId'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      address: map['address'] as String? ?? '',
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      daySingleRoomPrice: (map['daySingleRoomPrice'] as num).toDouble(),
      dayDoubleRoomPrice: (map['dayDoubleRoomPrice'] as num).toDouble(),
      dayTwinRoomPrice: (map['dayTwinRoomPrice'] as num).toDouble(),
      dayVipSinglePrice: (map['dayVipSinglePrice'] as num).toDouble(),
      dayVipDoublePrice: (map['dayVipDoublePrice'] as num).toDouble(),
      nightSingleRoomPrice: (map['nightSingleRoomPrice'] as num).toDouble(),
      nightDoubleRoomPrice: (map['nightDoubleRoomPrice'] as num).toDouble(),
      nightTwinRoomPrice: (map['nightTwinRoomPrice'] as num).toDouble(),
      nightVipSinglePrice: (map['nightVipSinglePrice'] as num).toDouble(),
      nightVipDoublePrice: (map['nightVipDoublePrice'] as num).toDouble(),
      dayCheckInTime: map['dayCheckInTime'] as String? ?? '08:00',
      dayCheckOutTime: map['dayCheckOutTime'] as String? ?? '18:00',
      nightCheckInTime: map['nightCheckInTime'] as String? ?? '14:00',
      nightCheckOutTime: map['nightCheckOutTime'] as String? ?? '12:00',
      description: map['description'] as String,
      imageUrls: map['imageUrls'] != null && (map['imageUrls'] as String).isNotEmpty
          ? (map['imageUrls'] as String).split(',')
          : [],
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
