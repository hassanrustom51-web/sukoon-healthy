import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../services/appointmints_service.dart';
import 'widgets/app_card.dart';
import 'widgets/app_colors.dart';

class MyAppointmentsPage extends StatelessWidget {
  MyAppointmentsPage({super.key});

  final AppointmentsService _appointmentsService = AppointmentsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('مواعيدي'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: _appointmentsService.currentUserAppointmentsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'حدث خطأ أثناء تحميل مواعيدك',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                ),
              ),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildAppointmentCard(appointment),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 70,
              color: AppColors.primaryDark,
            ),
            const SizedBox(height: 18),
            Text(
              'لا توجد مواعيد حتى الآنن',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'عندما تقوم بحجز موعد سيظهر هنا.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(AppointmentModel appointment) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.person_outline, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (appointment.doctorSpecialty.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        appointment.doctorSpecialty,
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _buildStatusBadge(appointment.status),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'التاريخ',
            appointment.date,
          ),
          const SizedBox(height: 10),
          _buildInfoRow(
            Icons.access_time,
            'الوقت',
            '${appointment.startTime} - ${appointment.endTime}',
          ),
          const SizedBox(height: 10),
          _buildInfoRow(
            Icons.payments_outlined,
            'السعر',
            '${appointment.price} جنيه',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 10),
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
    );
  }

  Widget _buildStatusBadge(String status) {
    String label;

    switch (status) {
      case 'confirmed':
        label = 'مؤكد';
        break;

      case 'cancelled':
        label = 'ملغي';
        break;

      case 'completed':
        label = 'مكتمل';
        break;

      case 'pending':
        label = 'قيد الانتظار';
        break;

      default:
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.primaryDark,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
