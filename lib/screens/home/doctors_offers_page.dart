import 'package:flutter/material.dart';

import '../../services/doctors_service.dart';
import 'widgets/app_card.dart';
import 'widgets/app_colors.dart';
import 'doctor_booking_page.dart';

class DoctorsOffersPage extends StatelessWidget {
  DoctorsOffersPage({super.key});

  final DoctorsService _doctorsService = DoctorsService();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _doctorsService.doctorsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _buildError(context);
            }

            final doctors = snapshot.data ?? [];

            // المستخدم يرى الأطباء النشطين فقط.
            final activeDoctors = doctors.where((doctor) {
              return doctor['active'] == true;
            }).toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context)),

                if (activeDoctors.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final doctor = activeDoctors[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _buildDoctorOffer(context, doctor),
                        );
                      }, childCount: activeDoctors.length),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'العروض والجلسات',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اختر الأخصائي المناسب لاحتياجك واحجز جلستك بسهولة',
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorOffer(BuildContext context, Map<String, dynamic> doctor) {
    final scheme = Theme.of(context).colorScheme;

    final name = (doctor['name'] ?? 'طبيب').toString();
    final specialty = (doctor['specialty'] ?? 'أخصائي نفسي').toString();
    final price = (doctor['price'] ?? 'غير محدد').toString();
    final nextAppointment = (doctor['nextAppointment'] ?? 'غير متاح')
        .toString();
    final image = (doctor['image'] ?? '').toString();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDoctorImage(context: context, image: image, name: name),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(
                      Icons.psychology_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        specialty,
                        style: TextStyle(
                          color: scheme.onSurface.withValues(alpha: 0.65),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _infoItem(
                        context,
                        icon: Icons.payments_outlined,
                        title: 'السعر',
                        value: '$price جنيه',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _infoItem(
                        context,
                        icon: Icons.calendar_today_outlined,
                        title: 'أقرب موعد',
                        value: nextAppointment,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DoctorBookingPage(
                            doctorId: (doctor['id'] ?? '').toString(),
                            doctorName: name,
                            specialty: specialty,
                            price: price,
                            image: image,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'احجز موعد',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorImage({
    required BuildContext context,
    required String image,
    required String name,
  }) {
    if (image.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: Image.network(
          image,
          height: 150,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) {
            return _defaultDoctorImage(context);
          },
        ),
      );
    }

    return _defaultDoctorImage(context);
  }

  Widget _defaultDoctorImage(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.primary.withValues(alpha: 0.16),
            AppColors.primary.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Center(
        child: Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.person_outline_rounded,
            size: 42,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _infoItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: scheme.onSurface.withValues(alpha: 0.55),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 45,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'لا توجد عروض متاحة حاليًا',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'سنخبرك عند توفر أخصائيين وجلسات جديدة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_outlined, size: 60, color: scheme.error),
            const SizedBox(height: 16),
            Text(
              'تعذر تحميل العروض',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'تأكد من اتصال الإنترنت وحاول مرة أخرى.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
