import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/paymint_request_model.dart';

class PaymentRequestsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _requestsCollection =>
      _firestore.collection('payment_requests');

  CollectionReference<Map<String, dynamic>> get _slotsCollection =>
      _firestore.collection('doctor_slots');

  // ============================================================
  // رفع إيصال الدفع إلى Firebase Storage
  // ============================================================

  Future<String> uploadReceipt({
    required File file,
    required String requestId,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final storageRef = _storage
        .ref()
        .child('payment_receipts')
        .child(user.uid)
        .child('$requestId.jpg');

    try {
      final TaskSnapshot uploadSnapshot = await storageRef.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      if (uploadSnapshot.state != TaskState.success) {
        throw Exception('فشل رفع إيصال الدفع');
      }

      final String downloadUrl = await storageRef.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      debugPrint('❌ RECEIPT UPLOAD ERROR: $e');
      throw Exception('تعذر رفع إيصال الدفع');
    }
  }

  // ============================================================
  // إنشاء طلب دفع
  // ============================================================

  Future<String> createPaymentRequest({
    required String doctorId,
    required String doctorName,
    required String specialty,
    required String slotId,
    required String date,
    required String startTime,
    required String endTime,
    required String price,
    required File receiptFile,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    // ----------------------------------------------------------
    // قراءة الموعد
    // ----------------------------------------------------------

    final DocumentReference<Map<String, dynamic>> slotRef = _slotsCollection
        .doc(slotId);

    final DocumentSnapshot<Map<String, dynamic>> slotSnapshot = await slotRef
        .get();

    if (!slotSnapshot.exists) {
      throw Exception('الموعد غير موجود');
    }

    final Map<String, dynamic>? slotData = slotSnapshot.data();

    if (slotData == null) {
      throw Exception('تعذر قراءة بيانات الموعد');
    }

    // ----------------------------------------------------------
    // التأكد من أن الموعد تابع للطبيب
    // ----------------------------------------------------------

    final String slotDoctorId = slotData['doctorId']?.toString() ?? '';

    if (slotDoctorId != doctorId) {
      throw Exception('الموعد لا ينتمي إلى الطبيب المحدد');
    }

    // ----------------------------------------------------------
    // التأكد من أن الموعد متاح
    // ----------------------------------------------------------

    final String slotStatus = slotData['status']?.toString() ?? '';

    if (slotStatus != 'available') {
      throw Exception('عذرًا، هذا الموعد لم يعد متاحًا');
    }

    // ----------------------------------------------------------
    // إنشاء ID لطلب الدفع
    // ----------------------------------------------------------

    final DocumentReference<Map<String, dynamic>> requestRef =
        _requestsCollection.doc();

    final String requestId = requestRef.id;
    // ----------------------------------------------------------
    // رفع صورة الإيصال
    // ----------------------------------------------------------

    final String receiptUrl = await uploadReceipt(
      file: receiptFile,
      requestId: requestId,
    );

    // ----------------------------------------------------------
    // إنشاء نموذج طلب الدفع
    // ----------------------------------------------------------

    final PaymentRequestModel request = PaymentRequestModel(
      id: requestId,
      userId: user.uid,
      doctorId: doctorId,
      doctorName: doctorName,
      specialty: specialty,
      slotId: slotId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      price: price,
      receiptUrl: receiptUrl,
      status: 'pending',
      createdAt: null,
      reviewedAt: null,
    );

    // ----------------------------------------------------------
    // حفظ الطلب في Firestore
    // ----------------------------------------------------------

    await requestRef.set({
      ...request.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    debugPrint('🔥 PAYMENT REQUEST SAVED: $requestId');

    return requestId;
  }

  // ============================================================
  // طلبات الدفع للمستخدم الحالي
  // ============================================================

  Stream<List<PaymentRequestModel>> currentUserRequestsStream() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(const []);
    }

    return _requestsCollection
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final List<PaymentRequestModel> requests = snapshot.docs.map((doc) {
            return PaymentRequestModel.fromMap(doc.id, doc.data());
          }).toList();

          requests.sort((a, b) {
            final DateTime? aDate = a.createdAt;
            final DateTime? bDate = b.createdAt;

            if (aDate == null && bDate == null) {
              return 0;
            }

            if (aDate == null) {
              return 1;
            }

            if (bDate == null) {
              return -1;
            }

            return bDate.compareTo(aDate);
          });

          return requests;
        });
  }

  // ============================================================
  // جميع طلبات الدفع للإدارة
  // ============================================================

  Stream<List<PaymentRequestModel>> allPaymentRequestsStream() {
    return _requestsCollection.snapshots().map((snapshot) {
      final List<PaymentRequestModel> requests = snapshot.docs.map((doc) {
        return PaymentRequestModel.fromMap(doc.id, doc.data());
      }).toList();

      requests.sort((a, b) {
        final DateTime? aDate = a.createdAt;
        final DateTime? bDate = b.createdAt;

        if (aDate == null && bDate == null) {
          return 0;
        }

        if (aDate == null) {
          return 1;
        }

        if (bDate == null) {
          return -1;
        }

        return bDate.compareTo(aDate);
      });

      return requests;
    });
  }

  // ============================================================
  // تغيير حالة طلب الدفع
  // ============================================================

  Future<void> updatePaymentRequestStatus({
    required String requestId,
    required String status,
  }) async {
    const Set<String> allowedStatuses = {'pending', 'confirmed', 'rejected'};

    if (!allowedStatuses.contains(status)) {
      throw Exception('حالة طلب الدفع غير صحيحة');
    }

    final DocumentReference<Map<String, dynamic>> requestRef =
        _requestsCollection.doc(requestId);

    await requestRef.update({
      'status': status,
      'reviewedAt': FieldValue.serverTimestamp(),
    });

    debugPrint(
      '🔥 PAYMENT REQUEST STATUS UPDATED: '
      '$requestId -> $status',
    );
  }
}
