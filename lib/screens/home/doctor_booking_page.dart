import 'package:flutter/material.dart';

import '../../models/doctor_slot_model.dart';
import '../../services/doctor_slots_service.dart';
import 'payment_page.dart';
import 'widgets/app_card.dart';
import 'widgets/app_colors.dart';

class DoctorBookingPage extends StatelessWidget {
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String price;
  final String image;

  DoctorBookingPage({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.price,
    this.image = '',
  });

  final DoctorSlotsService _slotsService = DoctorSlotsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('حجز موعد'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: StreamBuilder<List<DoctorSlotModel>>(
        stream: _slotsService.slotsStream(doctorId: doctorId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'خطأ تحميل المواعيد:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                ),
              ),
            );
          }
          final slots = snapshot.data ?? [];

          debugPrint('========== BOOKING DIAGNOSTICS ==========');
          debugPrint('Doctor ID received: "$doctorId"');
          debugPrint('Doctor name: "$doctorName"');
          debugPrint('Total slots received: ${slots.length}');

          for (final slot in slots) {
            debugPrint(
              'Slot ID: ${slot.id} | '
              'Slot doctorId: "${slot.doctorId}" | '
              'Date: ${slot.date} | '
              'Status: "${slot.status}"',
            );
          }

          final availableSlots = slots
              .where((slot) => slot.status == 'available')
              .toList();

          debugPrint('Available slots: ${availableSlots.length}');
          debugPrint('=========================================');
          if (availableSlots.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'لا توجد مواعيد متاحة حاليًاg',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 17),
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildDoctorHeader(),
              const SizedBox(height: 20),
              Text(
                'المواعيد المتاحة',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...availableSlots.map((slot) => _buildSlotCard(context, slot)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDoctorHeader() {
    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: image.isNotEmpty
                ? Image.network(
                    image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage();
                    },
                  )
                : _buildPlaceholderImage(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctorName,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  specialty,
                  style: TextStyle(color: AppColors.primaryDark, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '$price جنيه',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      color: AppColors.primaryLight,
      child: Icon(Icons.person, size: 40, color: AppColors.primaryDark),
    );
  }

  Widget _buildSlotCard(BuildContext context, DoctorSlotModel slot) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showSelectedSlot(context, slot),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.calendar_month,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slot.date,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${slot.startTime} - ${slot.endTime}',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSelectedSlot(BuildContext context, DoctorSlotModel slot) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تأكيد الموعد',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildBookingInfo('الطبيب', doctorName),
              _buildBookingInfo('التخصص', specialty),
              _buildBookingInfo('التاريخ', slot.date),
              _buildBookingInfo('الوقت', '${slot.startTime} - ${slot.endTime}'),
              _buildBookingInfo('السعر', '$price جنيه'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _openPaymentPage(context, sheetContext, slot);
                  },
                  child: const Text('حجز موعد'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookingInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  void _openPaymentPage(
    BuildContext pageContext,
    BuildContext sheetContext,
    DoctorSlotModel slot,
  ) {
    // إنشاء صفحة الدفع قبل إغلاق نافذة التأكيد.
    final paymentRoute = MaterialPageRoute<void>(
      builder: (routeContext) {
        return PaymentPage(
          doctorId: doctorId,
          doctorName: doctorName,
          specialty: specialty,
          price: price,
          slotId: slot.id,
          date: slot.date,
          startTime: slot.startTime,
          endTime: slot.endTime,
        );
      },
    );

    // إغلاق نافذة التأكيد أولًا.
    Navigator.of(sheetContext).pop();

    // فتح صفحة الدفع باستخدام Navigator الخاص بصفحة الحجز.
    Navigator.of(pageContext)
        .push(paymentRoute)
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('❌ OPEN PAYMENT PAGE ERROR: $error');
          debugPrintStack(stackTrace: stackTrace);

          return;
        });
  }
}
