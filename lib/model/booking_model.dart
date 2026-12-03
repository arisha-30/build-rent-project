import 'equipment_model.dart';

class Booking {
  const Booking({
    required this.id,
    required this.equipment,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalAmount,
    this.customerEmail = 'user@gmail.com',
    this.customerId = 'demo-customer',
  });
  final String id, status, customerEmail, customerId;
  String get vendorId => equipment.vendorId;
  // Preserve the agreed equipment details and price when the catalogue changes.
  final Equipment equipment;
  final DateTime startDate, endDate;
  final int totalAmount;
  Booking withStatus(String value) => Booking(
    id: id,
    equipment: equipment,
    startDate: startDate,
    endDate: endDate,
    status: value,
    totalAmount: totalAmount,
    customerEmail: customerEmail,
    customerId: customerId,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'equipment': equipment.toJson(),
    'start': startDate.toIso8601String(),
    'end': endDate.toIso8601String(),
    'status': status,
    'total': totalAmount,
    'customer': customerEmail,
    'customerId': customerId,
  };
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
    id: j['id'],
    equipment: Equipment.fromJson(j['equipment']),
    startDate: DateTime.parse(j['start']),
    endDate: DateTime.parse(j['end']),
    status: j['status'],
    totalAmount: j['total'],
    customerEmail: j['customer'],
    customerId: j['customerId'] ?? 'demo-customer',
  );
}
