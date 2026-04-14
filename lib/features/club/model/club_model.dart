// class ClubModel {
//   final String id;
//   final String name;
//   final String description;
//   final String address;
//   final String openTime;
//   final String closeTime;
//   final Map<String, bool> workingDays;
//   final String logo;
//   final bool flexibleReservation;
//   final bool isActive; // ADDED: is_active field

//   ClubModel({
//     required this.id,
//     required this.name,
//     required this.description,
//     required this.address,
//     required this.openTime,
//     required this.closeTime,
//     required this.workingDays,
//     required this.logo,
//     required this.flexibleReservation,
//     required this.isActive, // ADDED
//   });

//   factory ClubModel.fromJson(Map<String, dynamic> json) {
//     return ClubModel(
//       id: json['id'],
//       name: json['name'],
//       description: json['description'],
//       address: json['address'],
//       openTime: json['open_time'],
//       closeTime: json['close_time'],
//       workingDays: (json['working_days'] as Map<String, dynamic>).map(
//         (k, v) => MapEntry(k, v as bool),
//       ),
//       logo: json['logo'],
//       flexibleReservation: json['flexible_reservation'],
//       isActive: json['is_active'], // ADDED
//     );
//   }
// }

class ClubModel {
  final String id;
  final String name;
  final String description;
  final String address;
  final String latitude; // "120.000000"
  final String longitude; // "120.000000"
  final String openTime;
  final String closeTime;
  final Map<String, bool> workingDays;
  final String logo;
  final bool flexibleReservation;
  final bool isActive;

  ClubModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openTime,
    required this.closeTime,
    required this.workingDays,
    required this.logo,
    required this.flexibleReservation,
    required this.isActive,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) {
    return ClubModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] ?? '0').toString(),
      longitude: (json['longitude'] ?? '0').toString(),
      openTime: json['open_time'] as String,
      closeTime: json['close_time'] as String,
      workingDays: (json['working_days'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as bool),
      ),
      logo: json['logo'] as String,
      flexibleReservation: json['flexible_reservation'] as bool,
      isActive: json['is_active'] as bool,
    );
  }
}
