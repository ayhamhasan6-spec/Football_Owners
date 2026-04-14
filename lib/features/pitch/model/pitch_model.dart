class PitchModel {
  final String id;
  final String name;
  final String image;
  final bool isActive;
  final String? type;
  final String? sizeHigh;
  final String? sizeWidth;
  final String? priceFirst;
  final String? priceSecond;
  final String? timeInterval;

  PitchModel({
    required this.id,
    required this.name,
    required this.image,
    required this.isActive,
    this.type,
    this.sizeHigh,
    this.sizeWidth,
    this.priceFirst,
    this.priceSecond,
    this.timeInterval,
  });

  factory PitchModel.fromJson(Map<String, dynamic> json) {
    return PitchModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      isActive:
          json['is_active'] == true || json['is_active'].toString() == 'true',
      type: json['type']?.toString(),
      sizeHigh: json['size_high']?.toString(),
      sizeWidth: json['size_width']?.toString(),
      priceFirst: json['price_first']?.toString(),
      priceSecond: json['price_second']?.toString(),
      timeInterval: json['time_interval']?.toString(),
    );
  }
}
