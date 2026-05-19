class BookingEquipmentItem {
  final String id;
  final int quantity;
  final double? price;
  final String? name;
  final String? image;

  BookingEquipmentItem({
    required this.id,
    required this.quantity,
    this.price,
    this.name,
    this.image,
  });

  factory BookingEquipmentItem.fromJson(Map<String, dynamic> json) {
    return BookingEquipmentItem(
      id: json['id'].toString(),
      quantity:
          json['quantity'] is int
              ? json['quantity']
              : int.tryParse(json['quantity'].toString()) ?? 1,
      price:
          json['price'] != null
              ? double.tryParse(json['price'].toString())
              : null,
      name: json['name']?.toString(),
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'quantity': quantity};
  }
}

class BookingModel {
  final String id;
  final String date;
  final String startTime;
  final String endTime;
  final String price;
  final String? finalPrice;
  final double? finalPriceWithDeposit;
  final String statusDisplay;
  final String? playerName;
  final String? fullName;
  final String? phone;
  final bool byOwner;
  final String? createdAt;
  final String? updatedAt;
  final String? pitchName;
  final String? paymentStatus;
  final String? noteOwner;
  final List<BookingEquipmentItem> equipments;

  BookingModel({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.finalPrice,
    this.finalPriceWithDeposit,
    required this.statusDisplay,
    this.playerName,
    this.fullName,
    this.phone,
    required this.byOwner,
    this.createdAt,
    this.updatedAt,
    this.pitchName,
    this.paymentStatus,
    this.noteOwner,
    this.equipments = const [],
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    List<BookingEquipmentItem> eqList = [];
    if (json['equipments'] != null && json['equipments'] is List) {
      eqList =
          (json['equipments'] as List)
              .map((e) => BookingEquipmentItem.fromJson(e))
              .toList();
    }

    return BookingModel(
      id: json['id'].toString(),
      date: json['date'].toString(),
      startTime: json['start_time'].toString(),
      endTime: json['end_time'].toString(),
      price: json['price']?.toString() ?? '',
      finalPrice: json['final_price']?.toString(),
      finalPriceWithDeposit:
          json['final_price_with_deposit'] != null
              ? (json['final_price_with_deposit'] is num
                  ? (json['final_price_with_deposit'] as num).toDouble()
                  : double.tryParse(
                    json['final_price_with_deposit'].toString(),
                  ))
              : null,
      statusDisplay: json['status_display']?.toString() ?? '',
      playerName: json['player_name']?.toString(),
      fullName: json['full_name']?.toString(),
      phone: json['phone']?.toString(),
      byOwner: json['by_owner'] == true,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      pitchName: json['pitch_name']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
      noteOwner: json['note_owner']?.toString(),
      equipments: eqList,
    );
  }

  double get totalEquipmentPrice {
    return equipments.fold(0.0, (sum, eq) => sum + (eq.price ?? 0.0));
  }

  int get totalEquipmentQuantity {
    return equipments.fold(0, (sum, eq) => sum + eq.quantity);
  }
}
