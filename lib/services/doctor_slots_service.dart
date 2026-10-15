import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/doctor_slot_model.dart';

import 'package:flutter/foundation.dart';

class DoctorSlotsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _slotsCollection =>
      _firestore.collection('doctor_slots');

  // ============================================================
  // الاستماع إلى مواعيد طبيب معين
  // ============================================================

  Stream<List<DoctorSlotModel>> slotsStream({required String doctorId}) {
    return _slotsCollection
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('date')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return DoctorSlotModel.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // ============================================================
  // جلب مواعيد طبيب معين
  // ============================================================

  Future<List<Map<String, dynamic>>> getSlots({
    required String doctorId,
  }) async {
    final snapshot = await _slotsCollection
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('date')
        .get();

    return snapshot.docs.map((doc) {
      return {'id': doc.id, ...doc.data()};
    }).toList();
  }

  // ============================================================
  // إضافة موعد واحد يدويًا
  // ============================================================

  Future<String> addSlot({
    required String doctorId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      debugPrint('ADD SLOT: بدء محاولة الحفظ');
      debugPrint('doctorId: $doctorId');
      debugPrint('date: $date');
      debugPrint('startTime: $startTime');
      debugPrint('endTime: $endTime');

      final doc = await _slotsCollection.add({
        'doctorId': doctorId,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'status': 'available',
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('ADD SLOT SUCCESS: ${doc.id}');

      return doc.id;
    } catch (error, stackTrace) {
      debugPrint('ADD SLOT FAILED: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }
  // ============================================================
  // توليد مواعيد الطبيب تلقائيًا
  //
  // weekday:
  // 1 = الاثنين
  // 2 = الثلاثاء
  // 3 = الأربعاء
  // 4 = الخميس
  // 5 = الجمعة
  // 6 = السبت
  // 7 = الأحد
  //
  // التاريخ: yyyy-MM-dd
  // الوقت: HH:mm
  // ============================================================

  Future<int> generateSlots({
    required String doctorId,
    required List<int> weekdays,
    required DateTime startDate,
    required int daysToGenerate,
    required String startTime,
    required String endTime,
    required int sessionMinutes,
  }) async {
    if (doctorId.trim().isEmpty) {
      throw ArgumentError('معرّف الطبيب غير صالح.');
    }

    if (weekdays.isEmpty || weekdays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError('يجب اختيار أيام عمل صحيحة.');
    }

    if (daysToGenerate < 1 || daysToGenerate > 90) {
      throw ArgumentError(
        'فترة إنشاء المواعيد يجب أن تكون من يوم إلى 90 يومًا.',
      );
    }

    if (sessionMinutes <= 0) {
      throw ArgumentError('مدة الجلسة يجب أن تكون أكبر من صفر.');
    }

    final startMinutes = _parseTime(startTime);
    final endMinutes = _parseTime(endTime);

    if (endMinutes <= startMinutes) {
      throw ArgumentError('وقت نهاية الدوام يجب أن يكون بعد بدايته.');
    }

    final selectedWeekdays = weekdays.toSet();

    // جلب المواعيد الحالية حتى لا نكرر المواعيد الموجودة.
    final existingSnapshot = await _slotsCollection
        .where('doctorId', isEqualTo: doctorId)
        .get();

    final existingKeys = <String>{};

    for (final doc in existingSnapshot.docs) {
      final data = doc.data();

      final date = data['date'] as String? ?? '';
      final start = data['startTime'] as String? ?? '';

      existingKeys.add(_slotKey(date, start));
    }

    var createdCount = 0;

    final firstDate = DateTime(startDate.year, startDate.month, startDate.day);

    for (var dayOffset = 0; dayOffset < daysToGenerate; dayOffset++) {
      final date = firstDate.add(Duration(days: dayOffset));

      if (!selectedWeekdays.contains(date.weekday)) {
        continue;
      }

      final dateString = _formatDate(date);

      for (
        var minute = startMinutes;
        minute + sessionMinutes <= endMinutes;
        minute += sessionMinutes
      ) {
        final slotStart = _formatTime(minute);
        final slotEnd = _formatTime(minute + sessionMinutes);

        final key = _slotKey(dateString, slotStart);

        // لا نعيد إنشاء موعد موجود مسبقًا.
        if (existingKeys.contains(key)) {
          continue;
        }

        // معرّف ثابت يمنع إنشاء نسخة ثانية من الموعد نفسه
        // عند إعادة تشغيل عملية التوليد.
        final documentId =
            '${doctorId}_${dateString}_'
            '${slotStart.replaceAll(':', '-')}';

        final slotRef = _slotsCollection.doc(documentId);

        final wasCreated = await _firestore.runTransaction<bool>((
          transaction,
        ) async {
          final currentSlot = await transaction.get(slotRef);

          if (currentSlot.exists) {
            return false;
          }

          transaction.set(slotRef, {
            'doctorId': doctorId,
            'date': dateString,
            'startTime': slotStart,
            'endTime': slotEnd,
            'status': 'available',
            'createdAt': FieldValue.serverTimestamp(),
          });

          return true;
        });

        if (wasCreated) {
          createdCount++;
          existingKeys.add(key);
        }
      }
    }

    return createdCount;
  }

  // ============================================================
  // تحويل الوقت HH:mm إلى دقائق
  // ============================================================

  int _parseTime(String value) {
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(value);

    if (match == null) {
      throw FormatException('صيغة الوقت غير صحيحة: $value. استخدم HH:mm.');
    }

    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);

    return hours * 60 + minutes;
  }

  // ============================================================
  // تنسيق التاريخ yyyy-MM-dd
  // ============================================================

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // ============================================================
  // تنسيق الوقت HH:mm
  // ============================================================

  String _formatTime(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // مفتاح مقارنة الموعد لمنع التكرار
  // ============================================================

  String _slotKey(String date, String startTime) {
    return '$date|$startTime';
  }

  // ============================================================
  // تعديل موعد
  // ============================================================

  Future<void> updateSlot({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    await _slotsCollection.doc(id).update(data);
  }

  // ============================================================
  // حذف موعد
  // ============================================================

  Future<void> deleteSlot(String id) async {
    await _slotsCollection.doc(id).delete();
  }

  // ============================================================
  // تغيير حالة الموعد
  // ============================================================

  Future<void> updateSlotStatus({
    required String id,
    required String status,
  }) async {
    const validStatuses = {'available', 'booked', 'blocked'};

    if (!validStatuses.contains(status)) {
      throw ArgumentError('حالة الموعد غير صالحة: $status');
    }

    await _slotsCollection.doc(id).update({'status': status});
  }

  // ============================================================
  // إغلاق الموعد أو إتاحته
  // ============================================================

  Future<void> toggleSlotStatus({
    required String id,
    required bool blocked,
  }) async {
    await _slotsCollection.doc(id).update({
      'status': blocked ? 'blocked' : 'available',
    });
  }
}
