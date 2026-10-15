import 'package:flutter/material.dart';

import '../../../services/doctors_service.dart';
import '../../home/widgets/app_colors.dart';

class AddDoctorPage extends StatefulWidget {
  final Map<String, dynamic>? doctor;

  const AddDoctorPage({super.key, this.doctor});

  bool get isEditing => doctor != null;

  @override
  State<AddDoctorPage> createState() => _AddDoctorPageState();
}

class _AddDoctorPageState extends State<AddDoctorPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _nextAppointmentController = TextEditingController();
  final _imageController = TextEditingController();

  final DoctorsService _doctorsService = DoctorsService();

  String _selectedSpecialty = 'أخصائي نفسي';
  bool _isActive = true;
  bool _isLoading = false;

  final List<String> _specialties = [
    'أخصائي نفسي',
    'معالجة نفسية',
    'استشاري أسري',
  ];

  @override
  void initState() {
    super.initState();

    final doctor = widget.doctor;

    if (doctor != null) {
      _nameController.text = (doctor['name'] ?? '').toString();
      _priceController.text = (doctor['price'] ?? '').toString();
      _nextAppointmentController.text = (doctor['nextAppointment'] ?? '')
          .toString();
      _imageController.text = (doctor['image'] ?? '').toString();

      final specialty = (doctor['specialty'] ?? '').toString();

      if (_specialties.contains(specialty)) {
        _selectedSpecialty = specialty;
      }

      _isActive = doctor['active'] == true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _nextAppointmentController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveDoctor() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    final price = _priceController.text.trim();
    final nextAppointment = _nextAppointmentController.text.trim().isEmpty
        ? 'غير متاح'
        : _nextAppointmentController.text.trim();
    final image = _imageController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.isEditing) {
        final doctorId = widget.doctor!['id']?.toString();

        if (doctorId == null || doctorId.isEmpty) {
          throw Exception('معرف الطبيب غير موجود');
        }

        await _doctorsService.updateDoctor(
          id: doctorId,
          data: {
            'name': name,
            'specialty': _selectedSpecialty,
            'price': price,
            'image': image,
            'active': _isActive,
            'nextAppointment': nextAppointment,
            'updatedAt': DateTime.now(),
          },
        );
      } else {
        await _doctorsService.addDoctor(
          name: name,
          specialty: _selectedSpecialty,
          price: price,
          image: image,
          active: _isActive,
          nextAppointment: nextAppointment,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'تم تعديل بيانات الطبيب بنجاح'
                : 'تمت إضافة الطبيب بنجاح',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditing ? 'تعديل الطبيب' : 'إضافة طبيب';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildHeader(),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'اسم الطبيب',
                    icon: Icons.person_outline_rounded,
                    hint: 'مثال: د. أحمد محمد',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال اسم الطبيب';
                    }

                    if (value.trim().length < 3) {
                      return 'اسم الطبيب قصير جداً';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedSpecialty,
                  decoration: _inputDecoration(
                    label: 'التخصص',
                    icon: Icons.medical_services_outlined,
                  ),
                  items: _specialties.map((specialty) {
                    return DropdownMenuItem<String>(
                      value: specialty,
                      child: Text(specialty),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      _selectedSpecialty = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'سعر الجلسة',
                    icon: Icons.payments_outlined,
                    hint: 'مثال: 25000',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال سعر الجلسة';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _nextAppointmentController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'الموعد القادم',
                    icon: Icons.calendar_today_outlined,
                    hint: 'مثال: اليوم 10:30 ص',
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _imageController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  decoration: _inputDecoration(
                    label: 'رابط صورة الطبيب',
                    icon: Icons.image_outlined,
                    hint: 'اختياري',
                  ),
                ),

                const SizedBox(height: 18),

                _buildActiveSwitch(),

                const SizedBox(height: 30),

                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveDoctor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primary.withValues(
                        alpha: 0.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            widget.isEditing
                                ? Icons.save_rounded
                                : Icons.person_add_alt_1_rounded,
                          ),
                    label: Text(
                      _isLoading
                          ? 'جاري الحفظ...'
                          : widget.isEditing
                          ? 'حفظ التعديلات'
                          : 'حفظ الطبيب',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.isEditing
                  ? Icons.edit_rounded
                  : Icons.person_add_alt_1_rounded,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isEditing ? 'تعديل بيانات الطبيب' : 'إضافة طبيب جديد',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.isEditing
                      ? 'قم بتعديل بيانات الطبيب ثم احفظ التغييرات.'
                      : 'أدخل بيانات الطبيب ليظهر في قائمة الأطباء.',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'حالة الطبيب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(_isActive ? 'الطبيب متاح حالياً' : 'الطبيب غير متاح'),
        value: _isActive,
        activeThumbColor: AppColors.primary,
        onChanged: (value) {
          setState(() {
            _isActive = value;
          });
        },
      ),
    );
  }
}
