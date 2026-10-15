import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/appointment_model.dart';

class AppointmentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _appointmentsCollection =>
      _firestore.collection('appointments');

  CollectionReference<Map<String, dynamic>> get _slotsCollection =>
      _firestore.collection('doctor_slots');

  CollectionReference<Map<String, dynamic>> get _doctorsCollection =>
      _firestore.collection('doctors');

  // ============================================================
  // إنشاء حجز للمستخدم الحالي
  // ============================================================

  Future<String> createAppointment({
    required String doctorId,
    required String slotId,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final appointmentRef = _appointmentsCollection.doc(slotId);
    final slotRef = _slotsCollection.doc(slotId);
    final doctorRef = _doctorsCollection.doc(doctorId);

    await _firestore.runTransaction((transaction) async {
      // ----------------------------------------------------------
      // 1. قراءة الطبيب
      // ----------------------------------------------------------

      final doctorSnapshot = await transaction.get(doctorRef);

      if (!doctorSnapshot.exists) {
        throw Exception('الطبيب غير موجود');
      }

      final doctorData = doctorSnapshot.data();

      if (doctorData == null) {
        throw Exception('تعذر قراءة بيانات الطبيب');
      }

      // ----------------------------------------------------------
      // 2. التأكد أن الطبيب نشط
      // ----------------------------------------------------------

      final doctorActive = doctorData['active'] == true;

      if (!doctorActive) {
        throw Exception('هذا الطبيب غير متاح للحجز حاليًا');
      }

      // ----------------------------------------------------------
      // 3. قراءة الموعد
      // ----------------------------------------------------------

      final slotSnapshot = await transaction.get(slotRef);

      if (!slotSnapshot.exists) {
        throw Exception('الموعد غير موجود');
      }

      final slotData = slotSnapshot.data();

      if (slotData == null) {
        throw Exception('تعذر قراءة بيانات الموعد');
      }

      // ----------------------------------------------------------
      // 4. التأكد أن الموعد تابع للطبيب
      // ----------------------------------------------------------

      final slotDoctorId = slotData['doctorId']?.toString() ?? '';

      if (slotDoctorId != doctorId) {
        throw Exception('هذا الموعد لا ينتمي إلى الطبيب المختار');
      }

      // ----------------------------------------------------------
      // 5. التأكد أن الموعد متاح
      // ----------------------------------------------------------

      final currentStatus = slotData['status']?.toString() ?? '';

      if (currentStatus != 'available') {
        throw Exception('عذرًا، هذا الموعد لم يعد متاحًا');
      }

      // ----------------------------------------------------------
      // 6. التأكد أن الحجز غير موجود
      // ----------------------------------------------------------

      final existingAppointmentSnapshot = await transaction.get(appointmentRef);

      if (existingAppointmentSnapshot.exists) {
        throw Exception('هذا الموعد محجوز بالفعل');
      }

      // ----------------------------------------------------------
      // 7. بيانات الطبيب
      // ----------------------------------------------------------

      final doctorName = doctorData['name']?.toString() ?? '';
      final doctorSpecialty = doctorData['specialty']?.toString() ?? '';
      final price = doctorData['price']?.toString() ?? '';
      // ----------------------------------------------------------
      // 8. بيانات الموعد
      // ----------------------------------------------------------

      final date = slotData['date']?.toString() ?? '';
      final startTime = slotData['startTime']?.toString() ?? '';
      final endTime = slotData['endTime']?.toString() ?? '';

      // ----------------------------------------------------------
      // 9. إنشاء الحجز
      // ----------------------------------------------------------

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
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // ----------------------------------------------------------
      // 10. تحويل الموعد إلى booked
      // ----------------------------------------------------------

      transaction.update(slotRef, {
        'status': 'booked',
        'bookedBy': user.uid,
        'appointmentId': slotId,
        'bookedAt': FieldValue.serverTimestamp(),
      });
    });

    return slotId;
  }

  // ============================================================
  // حجوزات المستخدم الحالي
  // ============================================================

  Stream<List<AppointmentModel>> currentUserAppointmentsStream() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value(const []);
    }

    return _appointmentsCollection
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final appointments = snapshot.docs.map((doc) {
            return AppointmentModel.fromMap(doc.id, doc.data());
          }).toList();

          appointments.sort((a, b) {
            final aDate = a.createdAt;
            final bDate = b.createdAt;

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

          return appointments;
        });
  }

  // ============================================================
  // جميع الحجوزات - للإدارة
  // ============================================================

  Stream<List<AppointmentModel>> allAppointmentsStream() {
    return _appointmentsCollection.snapshots().map((snapshot) {
      final appointments = snapshot.docs.map((doc) {
        return AppointmentModel.fromMap(doc.id, doc.data());
      }).toList();

      // الأحدث أولًا
      appointments.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;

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

      return appointments;
    });
  }

  // ============================================================
  // تغيير حالة الحجز - للإدارة
  // ============================================================

  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) async {
    const allowedStatuses = {'pending', 'confirmed', 'cancelled'};

    if (!allowedStatuses.contains(status)) {
      throw Exception('حالة الحجز غير صحيحة');
    }

    final appointmentRef = _appointmentsCollection.doc(appointmentId);

    await appointmentRef.update({'status': status});
  }

  // ============================================================
  // حذف الحجز وإرجاع الـ Slot إلى available
  // ============================================================
  Future<void> deleteAppointment(String appointmentId) async {
    final appointmentRef = _appointmentsCollection.doc(appointmentId);

    await _firestore.runTransaction((transaction) async {
      // ----------------------------------------------------------
      // 1. قراءة الحجز
      // ----------------------------------------------------------

      final appointmentSnapshot = await transaction.get(appointmentRef);

      if (!appointmentSnapshot.exists) {
        throw Exception('الحجز غير موجود');
      }

      final appointmentData = appointmentSnapshot.data();

      if (appointmentData == null) {
        throw Exception('تعذر قراءة بيانات الحجز');
      }

      // ----------------------------------------------------------
      // 2. الحصول على slotId
      // ----------------------------------------------------------

      final slotId = appointmentData['slotId']?.toString() ?? appointmentId;

      final slotRef = _slotsCollection.doc(slotId);

      // ----------------------------------------------------------
      // 3. قراءة الـ Slot
      // ----------------------------------------------------------

      final slotSnapshot = await transaction.get(slotRef);

      // ----------------------------------------------------------
      // 4. إعادة الـ Slot إلى available
      // ----------------------------------------------------------

      if (slotSnapshot.exists) {
        transaction.update(slotRef, {
          'status': 'available',
          'bookedBy': FieldValue.delete(),
          'appointmentId': FieldValue.delete(),
          'bookedAt': FieldValue.delete(),
        });
      }

      // ----------------------------------------------------------
      // 5. حذف الحجز
      // ----------------------------------------------------------

      transaction.delete(appointmentRef);
    });
  }
}
