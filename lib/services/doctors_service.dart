import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _doctorsCollection =>
      _firestore.collection('doctors');

  // جلب الأطباء بشكل مباشر
  Future<List<Map<String, dynamic>>> getDoctors() async {
    final snapshot = await _doctorsCollection.get();

    return snapshot.docs.map((doc) {
      return {'id': doc.id, ...doc.data()};
    }).toList();
  }

  // الاستماع للأطباء بشكل مباشر
  Stream<List<Map<String, dynamic>>> doctorsStream() {
    return _doctorsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {'id': doc.id, ...doc.data()};
      }).toList();
    });
  }

  // إضافة طبيب
  Future<String> addDoctor({
    required String name,
    required String specialty,
    required String price,
    String image = '',
    bool active = true,
    String nextAppointment = 'غير متاح',
  }) async {
    final doc = await _doctorsCollection.add({
      'name': name,
      'specialty': specialty,
      'price': price,
      'image': image,
      'active': active,
      'nextAppointment': nextAppointment,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // تعديل طبيب
  Future<void> updateDoctor({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    await _doctorsCollection.doc(id).update(data);
  }

  // حذف طبيب
  Future<void> deleteDoctor(String id) async {
    await _doctorsCollection.doc(id).delete();
  }

  // تغيير حالة الطبيب
  Future<void> toggleDoctorStatus({
    required String id,
    required bool active,
  }) async {
    await _doctorsCollection.doc(id).update({'active': active});
  }
}
