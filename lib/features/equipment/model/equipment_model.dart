class EquipmentModel {
  final String id;
  final String name;
  final String? description;
  final String? image;
  final double? price;
  final int? quantity;
  final bool? isActive;

  EquipmentModel({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.price,
    this.quantity,
    this.isActive,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'].toString(),
      name: json['name'].toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      price:
          json['price'] != null
              ? double.tryParse(json['price'].toString())
              : null,
      quantity:
          json['quantity'] != null
              ? int.tryParse(json['quantity'].toString())
              : null,
      isActive: json['is_active'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'price': price,
      'quantity': quantity,
      'is_active': isActive,
    };
  }

  EquipmentModel copyWith({
    String? id,
    String? name,
    String? description,
    String? image,
    double? price,
    int? quantity,
    bool? isActive,
  }) {
    return EquipmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      isActive: isActive ?? this.isActive,
    );
  }
}

// For booking equipment selection
class BookingEquipment {
  final String id;
  final String name;
  final String? image;
  final double price;
  int quantity;
  final int maxQuantity;

  BookingEquipment({
    required this.id,
    required this.name,
    this.image,
    required this.price,
    this.quantity = 1,
    required this.maxQuantity,
  });
}
