import 'package:flutter/material.dart';

import '../../../services/doctors_service.dart';
import '../../home/widgets/app_card.dart';
import '../../home/widgets/app_colors.dart';
import 'add_doctor_page.dart';
import 'doctor_schedule_page.dart';

class DoctorsManagementPage extends StatefulWidget {
  const DoctorsManagementPage({super.key});

  @override
  State<DoctorsManagementPage> createState() => _DoctorsManagementPageState();
}

class _DoctorsManagementPageState extends State<DoctorsManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  final DoctorsService _doctorsService = DoctorsService();

  String selectedSpecialty = 'الكل';

  final List<String> specialties = [
    'الكل',
    'أخصائي نفسي',
    'معالجة نفسية',
    'استشاري أسري',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterDoctors(
    List<Map<String, dynamic>> doctors,
  ) {
    final search = _searchController.text.trim().toLowerCase();

    return doctors.where((doctor) {
      final name = (doctor['name'] ?? '').toString().toLowerCase();
      final specialty = (doctor['specialty'] ?? '').toString();

      final matchesSearch =
          search.isEmpty ||
          name.contains(search) ||
          specialty.toLowerCase().contains(search);

      final matchesSpecialty =
          selectedSpecialty == 'الكل' || specialty == selectedSpecialty;

      return matchesSearch && matchesSpecialty;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'إدارة الأطباء',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDoctor,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'إضافة طبيب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _doctorsService.doctorsStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allDoctors = snapshot.data ?? [];
              final filteredDoctors = _filterDoctors(allDoctors);

              return Column(
                children: [
                  _buildTopSection(),
                  Expanded(
                    child: filteredDoctors.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                            itemCount: filteredDoctors.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              return _buildDoctorCard(filteredDoctors[index]);
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Column(
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'ابحث عن طبيب...',
                border: InputBorder.none,
                icon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: specialties.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final specialty = specialties[index];
                final selected = specialty == selectedSpecialty;

                return ChoiceChip(
                  label: Text(specialty),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      selectedSpecialty = specialty;
                    });
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : Colors.black12,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    final bool isActive = doctor['active'] == true;

    final String name = (doctor['name'] ?? 'بدون اسم').toString();

    final String specialty = (doctor['specialty'] ?? 'غير محدد').toString();

    final String price = (doctor['price'] ?? '0').toString();

    final String nextAppointment = (doctor['nextAppointment'] ?? 'غير متاح')
        .toString();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _buildDoctorAvatar(doctor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      specialty,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(isActive),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.payments_outlined,
                  title: 'السعر',
                  value: '$price ج.س',
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.schedule_rounded,
                  title: 'أقرب موعد',
                  value: nextAppointment,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _editDoctor(doctor),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('تعديل'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () => _showDoctorOptions(doctor),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.primaryDark,
                ),
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorAvatar(Map<String, dynamic> doctor) {
    final String image = (doctor['image'] ?? '').toString();

    if (image.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.network(
          image,
          width: 68,
          height: 68,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildDefaultAvatar();
          },
        ),
      );
    }

    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.person_rounded,
        size: 38,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryLight : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'نشط' : 'غير نشط',
        style: TextStyle(
          color: isActive ? AppColors.primaryDark : Colors.grey.shade600,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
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
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.medical_services_outlined,
                size: 45,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'لا يوجد أطباء',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'لم نجد طبيباً يطابق البحث أو الفلتر المحدد.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ أثناء تحميل الأطباء',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                setState(() {});
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  void _addDoctor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddDoctorPage()),
    );
  }

  void _editDoctor(Map<String, dynamic> doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddDoctorPage(doctor: doctor)),
    );
  }

  void _showDoctorOptions(Map<String, dynamic> doctor) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        final bool isActive = doctor['active'] == true;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),

                // إدارة المواعيد
                ListTile(
                  leading: const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('إدارة المواعيد'),
                  onTap: () {
                    Navigator.pop(context);

                    final doctorId = doctor['id']?.toString();

                    final doctorName = (doctor['name'] ?? 'الطبيب').toString();

                    if (doctorId == null || doctorId.isEmpty) {
                      _showMessage('معرف الطبيب غير موجود');
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DoctorSchedulePage(
                          doctorId: doctorId,
                          doctorName: doctorName,
                        ),
                      ),
                    );
                  },
                ),

                // تفعيل / تعطيل الطبيب
                ListTile(
                  leading: Icon(
                    isActive
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(isActive ? 'تعطيل الطبيب' : 'تفعيل الطبيب'),
                  onTap: () {
                    Navigator.pop(context);
                    _toggleDoctorStatus(doctor);
                  },
                ),

                // حذف الطبيب
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  title: const Text('حذف الطبيب'),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDelete(doctor);
                  },
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleDoctorStatus(Map<String, dynamic> doctor) async {
    final String? id = doctor['id']?.toString();

    if (id == null || id.isEmpty) {
      _showMessage('معرف الطبيب غير موجود');
      return;
    }

    final bool currentStatus = doctor['active'] == true;

    final bool newStatus = !currentStatus;

    try {
      await _doctorsService.toggleDoctorStatus(id: id, active: newStatus);

      if (!mounted) return;

      _showMessage(newStatus ? 'تم تفعيل الطبيب' : 'تم تعطيل الطبيب');
    } catch (e) {
      if (!mounted) return;
      _showMessage('تعذر تحديث حالة الطبيب');
    }
  }

  void _confirmDelete(Map<String, dynamic> doctor) {
    final String? id = doctor['id']?.toString();

    final String name = (doctor['name'] ?? 'هذا الطبيب').toString();

    if (id == null || id.isEmpty) {
      _showMessage('معرف الطبيب غير موجود');
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('حذف الطبيب'),
          content: Text('هل أنت متأكد من حذف $name؟'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);

                try {
                  await _doctorsService.deleteDoctor(id);

                  if (!mounted) return;

                  _showMessage('تم حذف الطبيب');
                } catch (e) {
                  if (!mounted) return;

                  _showMessage('تعذر حذف الطبيب');
                }
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
