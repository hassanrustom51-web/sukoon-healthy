import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentRequestModel {
  final String id;
  final String userId;

  final String doctorId;
  final String doctorName;
  final String specialty;

  final String slotId;
  final String date;
  final String startTime;
  final String endTime;

  final String price;

  /// رابط صورة إيصال الدفع في Firebase Storage
  final String receiptUrl;

  /// pending / confirmed / rejected
  final String status;

  final DateTime? createdAt;
  final DateTime? reviewedAt;

  const PaymentRequestModel({
    required this.id,
    required this.userId,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.slotId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.receiptUrl,
    required this.status,
    this.createdAt,
    this.reviewedAt,
  });

  factory PaymentRequestModel.fromMap(String id, Map<String, dynamic> map) {
    return PaymentRequestModel(
      id: id,
      userId: map['userId']?.toString() ?? '',
      doctorId: map['doctorId']?.toString() ?? '',
      doctorName: map['doctorName']?.toString() ?? '',
      specialty: map['specialty']?.toString() ?? '',
      slotId: map['slotId']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      startTime: map['startTime']?.toString() ?? '',
      endTime: map['endTime']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      receiptUrl: map['receiptUrl']?.toString() ?? '',
      status: map['status']?.toString() ?? 'pending',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      reviewedAt: map['reviewedAt'] is Timestamp
          ? (map['reviewedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'specialty': specialty,
      'slotId': slotId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'price': price,
      'receiptUrl': receiptUrl,
      'status': status,
      'createdAt': createdAt,
      'reviewedAt': reviewedAt,
    };
  }
}
