import 'equipment_model.dart';

class Booking {
  const Booking({
    required this.id,
    required this.equipment,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalAmount,
  });

  final String id;
  final Equipment equipment;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final int totalAmount;
}
