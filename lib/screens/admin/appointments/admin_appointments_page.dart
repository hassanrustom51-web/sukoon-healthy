import 'package:flutter/material.dart';

import '../../../models/appointment_model.dart';
import '../../../services/appointmints_service.dart';
import '../../home/widgets/app_card.dart';
import '../../home/widgets/app_colors.dart';

class AdminAppointmentsPage extends StatelessWidget {
  AdminAppointmentsPage({super.key});

  final AppointmentsService _appointmentsService = AppointmentsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'إدارة الحجوزات',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: StreamBuilder<List<AppointmentModel>>(
          stream: _appointmentsService.allAppointmentsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState(context, snapshot.error.toString());
            }

            final appointments = snapshot.data ?? [];

            if (appointments.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              itemCount: appointments.length,
              separatorBuilder: (context, index) {
                return const SizedBox(height: 14);
              },
              itemBuilder: (context, index) {
                final appointment = appointments[index];

                return _AppointmentCard(
                  appointment: appointment,
                  onStatusChanged: (status) {
                    _changeStatus(context, appointment, status);
                  },
                  onDelete: () {
                    _confirmDelete(context, appointment);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // تغيير حالة الحجز
  // ============================================================

  Future<void> _changeStatus(
    BuildContext context,
    AppointmentModel appointment,
    String status,
  ) async {
    try {
      await _appointmentsService.updateAppointmentStatus(
        appointmentId: appointment.id,
        status: status,
      );

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث حالة الحجز بنجاح')),
      );
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر تحديث حالة الحجز')));
    }
  }

  // ============================================================
  // تأكيد حذف الحجز
  // ============================================================

  void _confirmDelete(BuildContext context, AppointmentModel appointment) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الحجز'),
          content: Text(
            'هل أنت متأكد من حذف حجز ${appointment.doctorName}؟\n\n'
            'سيتم أيضًا إعادة الموعد إلى المواعيد المتاحة.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                try {
                  await _appointmentsService.deleteAppointment(appointment.id);

                  if (!context.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف الحجز وإتاحة الموعد من جديد'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تعذر حذف الحجز')),
                  );
                }
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // Empty State
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primaryDark,
                size: 40,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'لا توجد حجوزات حاليًا',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر حجوزات المستخدمين هنا عند إنشائها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Error State
  // ============================================================

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'تعذر تحميل الحجوزات',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// Appointment Card
// ================================================================

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onDelete;

  const _AppointmentCard({
    required this.appointment,
    required this.onStatusChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======================================================
          // الطبيب + الحالة
          // ======================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.medical_services_outlined,
                  color: AppColors.primaryDark,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName.isEmpty
                          ? 'طبيب'
                          : appointment.doctorName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appointment.doctorSpecialty.isEmpty
                          ? 'غير محدد'
                          : appointment.doctorSpecialty,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: appointment.status),
            ],
          ),

          const SizedBox(height: 18),

          const Divider(height: 1),

          const SizedBox(height: 16),

          // ======================================================
          // التاريخ
          // ======================================================
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            title: 'التاريخ',
            value: appointment.date.isEmpty ? 'غير محدد' : appointment.date,
          ),

          const SizedBox(height: 10),

          // ======================================================
          // الوقت
          // ======================================================
          _InfoRow(
            icon: Icons.access_time_rounded,
            title: 'الوقت',
            value: '${appointment.startTime} - ${appointment.endTime}',
          ),

          const SizedBox(height: 10),

          // ======================================================
          // السعر
          // ======================================================
          _InfoRow(
            icon: Icons.payments_outlined,
            title: 'السعر',
            value: appointment.price.isEmpty ? 'غير محدد' : appointment.price,
          ),

          const SizedBox(height: 10),

          // ======================================================
          // المستخدم
          // ======================================================
          _InfoRow(
            icon: Icons.person_outline_rounded,
            title: 'معرف المستخدم',
            value: appointment.userId,
          ),

          const SizedBox(height: 18),

          // ======================================================
          // الإجراءات
          // ======================================================
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showStatusMenu(context);
                  },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: const Text('تغيير الحالة'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: 'حذف الحجز',
                onPressed: onDelete,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.10),
                ),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // قائمة حالات الحجز
  // ============================================================

  void _showStatusMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'تغيير حالة الحجز',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),

                _StatusOption(
                  icon: Icons.hourglass_empty_rounded,
                  title: 'قيد الانتظار',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onStatusChanged('pending');
                  },
                ),

                _StatusOption(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'مؤكد',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onStatusChanged('confirmed');
                  },
                ),

                _StatusOption(
                  icon: Icons.cancel_outlined,
                  title: 'ملغي',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onStatusChanged('cancelled');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ================================================================
// Info Row
// ================================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryDark, size: 19),
        const SizedBox(width: 10),
        Text(
          '$title:',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ================================================================
// Status Badge
// ================================================================

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final _StatusData data = _statusData(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        data.label,
        style: TextStyle(
          color: data.foregroundColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  _StatusData _statusData(String status) {
    switch (status) {
      case 'confirmed':
        return _StatusData(
          label: 'مؤكد',
          backgroundColor: Colors.green.withValues(alpha: 0.12),
          foregroundColor: Colors.green.shade700,
        );

      case 'cancelled':
        return _StatusData(
          label: 'ملغي',
          backgroundColor: Colors.redAccent.withValues(alpha: 0.12),
          foregroundColor: Colors.redAccent,
        );

      case 'pending':
      default:
        return _StatusData(
          label: 'قيد الانتظار',
          backgroundColor: Colors.orange.withValues(alpha: 0.12),
          foregroundColor: Colors.orange.shade800,
        );
    }
  }
}

// ================================================================
// Status Data
// ================================================================

class _StatusData {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _StatusData({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });
}

// ================================================================
// Status Option
// ================================================================

class _StatusOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _StatusOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryDark),
      title: Text(title),
      onTap: onTap,
    );
  }
}
