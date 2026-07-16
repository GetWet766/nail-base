import 'appointment_status.dart';

class Appointment {
  final String id;
  final String clientId;
  final List<String> serviceIds;
  final DateTime dateTime;
  final double totalPrice;
  final double discount;
  final AppointmentStatus status;
  final String notes;
  final List<String> photoPaths;

  Appointment({
    required this.id,
    required this.clientId,
    required this.serviceIds,
    required this.dateTime,
    required this.totalPrice,
    this.discount = 0.0,
    this.status = AppointmentStatus.scheduled,
    this.notes = '',
    required this.photoPaths,
  });

  Appointment copyWith({
    String? id,
    String? clientId,
    List<String>? serviceIds,
    DateTime? dateTime,
    double? totalPrice,
    double? discount,
    AppointmentStatus? status,
    String? notes,
    List<String>? photoPaths,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      serviceIds: serviceIds ?? this.serviceIds,
      dateTime: dateTime ?? this.dateTime,
      totalPrice: totalPrice ?? this.totalPrice,
      discount: discount ?? this.discount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      photoPaths: photoPaths ?? this.photoPaths,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'serviceIds': serviceIds,
      'dateTime': dateTime.toIso8601String(),
      'totalPrice': totalPrice,
      'discount': discount,
      'status': status.id,
      'notes': notes,
      'photoPaths': photoPaths,
    };
  }

  factory Appointment.fromMap(Map<dynamic, dynamic> map) {
    return Appointment(
      id: map['id'] as String,
      clientId: map['clientId'] as String,
      serviceIds: List<String>.from(map['serviceIds'] as List),
      dateTime: DateTime.parse(map['dateTime'] as String),
      totalPrice: (map['totalPrice'] as num).toDouble(),
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      status: AppointmentStatus.fromId(map['status'] as String? ?? 'scheduled'),
      notes: map['notes'] as String? ?? '',
      photoPaths: List<String>.from(map['photoPaths'] as List? ?? []),
    );
  }
}

