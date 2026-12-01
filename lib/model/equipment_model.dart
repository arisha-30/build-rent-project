class Equipment {
  final String name, photo, rating;
  final int pricePerDay;
  String get price =>
      'Rs. ${pricePerDay.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')}';
  const Equipment(
    this.name,
    this.photo,
    this.pricePerDay,
    this.rating,
  );
}

// class EquipmentModel {
//   final String equipmentName;
//   DateTime? dateTime;
//   final double equipPrice;
//   final bool status;
//   final dynamic equipImage;

//   EquipmentModel({
//     required this.equipmentName,
//     required this.dateTime,
//     required this.equipPrice,
//     required this.status,
//     required this.equipImage,
//   });
// }
