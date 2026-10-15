import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _appointmentsCollection =>
      _firestore.collection('appointments');

  CollectionReference<Map<String, dynamic>> get _slotsCollection =>
      _firestore.collection('doctor_slots');

  CollectionReference<Map<String, dynamic>> get _doctorsCollection =>
      _firestore.collection('doctors');

  // ============================================================
  // إرسال طلب الدفع والحجز
  //
  // 1. يتأكد من تسجيل دخول المستخدم
  // 2. يتأكد أن الطبيب موجود ونشط
  // 3. يتأكد أن الموعد موجود ومتاحة للحجز
  // 4. يحجز الـ Slot مؤقتًا بحالة pending_payment
  // 5. يرفع صورة الإيصال إلى Firebase Storage
  // 6. يحفظ رابط الصورة داخل appointment
  // ============================================================

  Future<String> submitPaymentRequest({
    required String doctorId,
    required String slotId,
    required File receiptImage,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    if (!await receiptImage.exists()) {
      throw Exception('صورة الإيصال غير موجودة');
    }

    // ----------------------------------------------------------
    // المراجع
    // ----------------------------------------------------------

    final appointmentRef = _appointmentsCollection.doc(slotId);
    final slotRef = _slotsCollection.doc(slotId);
    final doctorRef = _doctorsCollection.doc(doctorId);

    // ----------------------------------------------------------
    // المرحلة الأولى:
    // التأكد من البيانات وحجز الـ Slot بشكل ذري
    // ----------------------------------------------------------

    String doctorName = '';
    String doctorSpecialty = '';
    String price = '';
    String date = '';
    String startTime = '';
    String endTime = '';

    await _firestore.runTransaction((transaction) async {
      // ========================================================
      // قراءة الطبيب
      // ========================================================

      final doctorSnapshot = await transaction.get(doctorRef);

      if (!doctorSnapshot.exists) {
        throw Exception('الطبيب غير موجود');
      }

      final doctorData = doctorSnapshot.data();

      if (doctorData == null) {
        throw Exception('تعذر قراءة بيانات الطبيب');
      }

      final doctorActive = doctorData['active'] == true;

      if (!doctorActive) {
        throw Exception('هذا الطبيب غير متاح للحجز حاليًا');
      }

      doctorName = doctorData['name']?.toString() ?? '';
      doctorSpecialty = doctorData['specialty']?.toString() ?? '';
      price = doctorData['price']?.toString() ?? '';

      // ========================================================
      // قراءة الـ Slot
      // ========================================================

      final slotSnapshot = await transaction.get(slotRef);

      if (!slotSnapshot.exists) {
        throw Exception('الموعد غير موجود');
      }

      final slotData = slotSnapshot.data();

      if (slotData == null) {
        throw Exception('تعذر قراءة بيانات الموعد');
      }

      // ========================================================
      // التأكد أن الموعد تابع للطبيب
      // ========================================================

      final slotDoctorId = slotData['doctorId']?.toString() ?? '';

      if (slotDoctorId != doctorId) {
        throw Exception('هذا الموعد لا ينتمي إلى الطبيب المختار');
      }

      // ========================================================
      // التأكد أن الموعد متاح
      // ========================================================

      final slotStatus = slotData['status']?.toString() ?? '';
      if (slotStatus != 'available') {
        throw Exception('عذرًا، هذا الموعد لم يعد متاحًا');
      }

      // ========================================================
      // منع إنشاء طلب دفع مكرر لنفس الـ Slot
      // ========================================================

      final appointmentSnapshot = await transaction.get(appointmentRef);

      if (appointmentSnapshot.exists) {
        throw Exception('يوجد طلب حجز لهذا الموعد بالفعل');
      }

      // ========================================================
      // بيانات الموعد
      // ========================================================

      date = slotData['date']?.toString() ?? '';
      startTime = slotData['startTime']?.toString() ?? '';
      endTime = slotData['endTime']?.toString() ?? '';

      // ========================================================
      // إنشاء طلب الحجز
      // ========================================================

      transaction.set(appointmentRef, {
        'userId': user.uid,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'slotId': slotId,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'price': price,

        // الطلب ينتظر مراجعة الإيصال من الإدارة
        'status': 'pending_payment',

        // معلومات الدفع
        'paymentStatus': 'pending',
        'receiptImageUrl': '',
        'receiptStoragePath': '',

        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // ========================================================
      // حجز الـ Slot مؤقتًا
      // ========================================================

      transaction.update(slotRef, {
        'status': 'pending_payment',
        'bookedBy': user.uid,
        'appointmentId': slotId,
        'bookedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    // ============================================================
    // المرحلة الثانية:
    // رفع صورة الإيصال إلى Firebase Storage
    // ============================================================

    final storagePath = 'payment_receipts/${user.uid}/$slotId/receipt.jpg';

    final storageRef = _storage.ref().child(storagePath);

    try {
      await storageRef.putFile(
        receiptImage,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final receiptUrl = await storageRef.getDownloadURL();

      // ========================================================
      // المرحلة الثالثة:
      // حفظ رابط الإيصال داخل طلب الحجز
      // ========================================================

      await appointmentRef.update({
        'receiptImageUrl': receiptUrl,
        'receiptStoragePath': storagePath,
        'paymentStatus': 'pending',
        'status': 'pending_payment',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return slotId;
    } catch (e) {
      // ========================================================
      // إذا فشل رفع الإيصال:
      // نحاول تنظيف الـ Storage إن كان الملف قد تم رفعه
      // ثم نعيد الـ Slot إلى available ونحذف الطلب
      // ========================================================

      try {
        await storageRef.delete();
      } catch (_) {
        // لا نوقف عملية التنظيف إذا لم يكن الملف موجودًا.
      }

      try {
        await _firestore.runTransaction((transaction) async {
          final slotSnapshot = await transaction.get(slotRef);

          if (slotSnapshot.exists) {
            final slotData = slotSnapshot.data();

            final bookedBy = slotData?['bookedBy']?.toString() ?? '';
            final currentAppointmentId =
                slotData?['appointmentId']?.toString() ?? '';
            // نعيد الموعد فقط إذا كان هذا الطلب هو الذي حجزه.
            if (bookedBy == user.uid && currentAppointmentId == slotId) {
              transaction.update(slotRef, {
                'status': 'available',
                'bookedBy': FieldValue.delete(),
                'appointmentId': FieldValue.delete(),
                'bookedAt': FieldValue.delete(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          }

          final appointmentSnapshot = await transaction.get(appointmentRef);

          if (appointmentSnapshot.exists) {
            transaction.delete(appointmentRef);
          }
        });
      } catch (_) {
        // الخطأ الأصلي هو الأهم للمستخدم.
      }

      throw Exception('تعذر رفع إيصال الدفع. حاول مرة أخرى');
    }
  }

  // ============================================================
  // إلغاء طلب دفع
  //
  // تستخدم لاحقًا إذا احتجنا إلغاء الطلب قبل تأكيد الإدارة.
  // ============================================================

  Future<void> cancelPaymentRequest({required String appointmentId}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final appointmentRef = _appointmentsCollection.doc(appointmentId);

    await _firestore.runTransaction((transaction) async {
      final appointmentSnapshot = await transaction.get(appointmentRef);

      if (!appointmentSnapshot.exists) {
        throw Exception('طلب الحجز غير موجود');
      }

      final appointmentData = appointmentSnapshot.data();

      if (appointmentData == null) {
        throw Exception('تعذر قراءة طلب الحجز');
      }

      final appointmentUserId = appointmentData['userId']?.toString() ?? '';

      if (appointmentUserId != user.uid) {
        throw Exception('لا يمكنك إلغاء هذا الطلب');
      }

      final status = appointmentData['status']?.toString() ?? '';

      if (status == 'confirmed') {
        throw Exception('لا يمكن إلغاء حجز مؤكد بهذه الطريقة');
      }

      final slotId = appointmentData['slotId']?.toString() ?? appointmentId;

      final slotRef = _slotsCollection.doc(slotId);

      final slotSnapshot = await transaction.get(slotRef);

      if (slotSnapshot.exists) {
        final slotData = slotSnapshot.data();

        final bookedBy = slotData?['bookedBy']?.toString() ?? '';

        final appointmentIdInSlot =
            slotData?['appointmentId']?.toString() ?? '';

        if (bookedBy == user.uid && appointmentIdInSlot == appointmentId) {
          transaction.update(slotRef, {
            'status': 'available',
            'bookedBy': FieldValue.delete(),
            'appointmentId': FieldValue.delete(),
            'bookedAt': FieldValue.delete(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      transaction.update(appointmentRef, {
        'status': 'cancelled',
        'paymentStatus': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
