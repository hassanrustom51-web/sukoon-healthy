import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorSlotModel {
  final String id;
  final String doctorId;
  final String date;
  final String startTime;
  final String endTime;
  final String status;
  final DateTime? createdAt;

  const DoctorSlotModel({
    required this.id,
    required this.doctorId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.createdAt,
  });

  factory DoctorSlotModel.fromMap(String id, Map<String, dynamic> map) {
    return DoctorSlotModel(
      id: id,
      doctorId: map['doctorId'] as String? ?? '',
      date: map['date'] as String? ?? '',
      startTime: map['startTime'] as String? ?? '',
      endTime: map['endTime'] as String? ?? '',
      status: map['status'] as String? ?? 'available',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
