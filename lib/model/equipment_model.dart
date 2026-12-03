import '../constants/images.dart';

class Equipment {
  final String name, photo, rating, category, description, location, condition;
  final String? equipmentId;
  final String vendorId;
  final int pricePerDay;
  final bool available;
  const Equipment(
    this.name,
    this.photo,
    this.pricePerDay,
    this.rating, {
    this.equipmentId,
    this.vendorId = 'demo-vendor',
    this.category = 'Excavators',
    this.description = 'Reliable equipment for your construction project.',
    this.location = 'Karachi',
    this.condition = 'Good',
    this.available = true,
  });
  String get id => equipmentId ?? photo;
  String get image => Images.equipment[photo] ?? Images.excavatorImage;
  String get price => money(pricePerDay);
  static String money(int value) =>
      'Rs. ${value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  Equipment copyWith({bool? available}) => Equipment(
    name,
    photo,
    pricePerDay,
    rating,
    equipmentId: id,
    vendorId: vendorId,
    category: category,
    description: description,
    location: location,
    condition: condition,
    available: available ?? this.available,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'vendorId': vendorId,
    'name': name,
    'photo': photo,
    'price': pricePerDay,
    'rating': rating,
    'category': category,
    'description': description,
    'location': location,
    'condition': condition,
    'available': available,
  };
  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
    j['name'],
    j['photo'],
    j['price'],
    j['rating'],
    equipmentId: j['id'],
    vendorId: j['vendorId'] ?? 'demo-vendor',
    category: j['category'],
    description: j['description'],
    location: j['location'],
    condition: j['condition'],
    available: j['available'],
  );
}
