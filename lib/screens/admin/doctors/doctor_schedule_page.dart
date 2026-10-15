import 'package:flutter/material.dart';

import '../../../models/doctor_slot_model.dart';
import '../../../services/doctor_slots_service.dart';

class DoctorSchedulePage extends StatefulWidget {
  final String doctorId;
  final String doctorName;

  const DoctorSchedulePage({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<DoctorSchedulePage> createState() => _DoctorSchedulePageState();
}

class _DoctorSchedulePageState extends State<DoctorSchedulePage> {
  final DoctorSlotsService _slotsService = DoctorSlotsService();

  Future<void> _addSlot() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _AddSlotSheet(doctorId: widget.doctorId, slotsService: _slotsService),
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تمت إضافة الموعد بنجاح')));
    }
  }

  Future<void> _generateSlots() async {
    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _GenerateSlotsSheet(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        slotsService: _slotsService,
      ),
    );

    if (!mounted) return;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result > 0
                ? 'تم إنشاء $result موعد بنجاح'
                : 'لم تتم إضافة مواعيد جديدة؛ قد تكون المواعيد موجودة مسبقًا',
          ),
        ),
      );
    }
  }

  Future<void> _toggleSlot(DoctorSlotModel slot) async {
    final blocked = slot.status == 'available';

    try {
      await _slotsService.toggleSlotStatus(id: slot.id, blocked: blocked);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(blocked ? 'تم إغلاق الموعد' : 'تم فتح الموعد')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر تحديث الموعد: $e')));
    }
  }

  Future<void> _deleteSlot(DoctorSlotModel slot) async {
    if (slot.status == 'booked') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا يمكن حذف موعد محجوز')));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الموعد'),
        content: Text(
          'هل تريد حذف موعد ${slot.date} '
          'من ${slot.startTime} إلى ${slot.endTime}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _slotsService.deleteSlot(slot.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم حذف الموعد')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر حذف الموعد: $e')));
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'available':
        return 'متاح';
      case 'booked':
        return 'محجوز';
      case 'blocked':
        return 'مغلق';
      default:
        return status;
    }
  }

  Color _statusColor(String status, ColorScheme colors) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'booked':
        return colors.primary;
      case 'blocked':
        return colors.error;
      default:
        return colors.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('جدول مواعيد الطبيب')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.doctorName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _addSlot,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة موعد يدوي'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _generateSlots,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('إنشاء مواعيد تلقائيًا'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<DoctorSlotModel>>(
              stream: _slotsService.slotsStream(doctorId: widget.doctorId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'حدث خطأ أثناء تحميل المواعيد:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final slots = snapshot.data ?? <DoctorSlotModel>[];

                if (slots.isEmpty) {
                  return const Center(
                    child: Text('لا توجد مواعيد لهذا الطبيب حتى الآن'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: slots.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    final statusColor = _statusColor(slot.status, colors);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.calendar_month),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    slot.date,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _statusLabel(slot.status),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 20),
                                const SizedBox(width: 8),
                                Text('${slot.startTime} - ${slot.endTime}'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (slot.status != 'booked')
                                  OutlinedButton.icon(
                                    onPressed: () => _toggleSlot(slot),
                                    icon: Icon(
                                      slot.status == 'available'
                                          ? Icons.lock
                                          : Icons.lock_open,
                                    ),
                                    label: Text(
                                      slot.status == 'available'
                                          ? 'إغلاق'
                                          : 'فتح',
                                    ),
                                  ),
                                if (slot.status != 'booked')
                                  OutlinedButton.icon(
                                    onPressed: () => _deleteSlot(slot),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('حذف'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// إضافة موعد يدويًا
// ============================================================

class _AddSlotSheet extends StatefulWidget {
  final String doctorId;
  final DoctorSlotsService slotsService;

  const _AddSlotSheet({required this.doctorId, required this.slotsService});

  @override
  State<_AddSlotSheet> createState() => _AddSlotSheetState();
}

class _AddSlotSheetState extends State<_AddSlotSheet> {
  final _formKey = GlobalKey<FormState>();

  final _dateController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final selected = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
    );

    if (selected == null || !mounted) return;

    setState(() {
      _dateController.text = _formatDate(selected);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await widget.slotsService.addSlot(
        doctorId: widget.doctorId,
        date: _dateController.text.trim(),
        startTime: _startController.text.trim(),
        endTime: _endController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذرت إضافة الموعد: $e')));

      setState(() => _saving = false);
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'هذا الحقل مطلوب';
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'إضافة موعد يدوي',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _chooseDate,
                decoration: const InputDecoration(
                  labelText: 'التاريخ',
                  hintText: 'اختر التاريخ',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'اختر تاريخ الموعد';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              _field(
                controller: _startController,
                label: 'وقت البداية',
                hint: '09:00',
              ),
              const SizedBox(height: 12),
              _field(
                controller: _endController,
                label: 'وقت النهاية',
                hint: '10:00',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('حفظ الموعد'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// إنشاء المواعيد تلقائيًا
// يستخدم خدمة التوليد الحالية دون تغيير.
// ============================================================

class _GenerateSlotsSheet extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final DoctorSlotsService slotsService;

  const _GenerateSlotsSheet({
    required this.doctorId,
    required this.doctorName,
    required this.slotsService,
  });

  @override
  State<_GenerateSlotsSheet> createState() => _GenerateSlotsSheetState();
}

class _GenerateSlotsSheetState extends State<_GenerateSlotsSheet> {
  final _formKey = GlobalKey<FormState>();

  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);

  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);

  final _daysController = TextEditingController(text: '30');
  final _sessionController = TextEditingController(text: '60');

  DateTime _startDate = DateTime.now();

  final Set<int> _weekdays = {1, 2, 3, 4, 5};

  bool _generating = false;

  static const Map<int, String> _weekdayNames = {
    1: 'الاثنين',
    2: 'الثلاثاء',
    3: 'الأربعاء',
    4: 'الخميس',
    5: 'الجمعة',
    6: 'السبت',
    7: 'الأحد',
  };

  @override
  void dispose() {
    _daysController.dispose();
    _sessionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  int _timeToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  Future<void> _chooseStartDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final initialDate = _startDate.isBefore(today) ? today : _startDate;

    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(
        initialDate.year,
        initialDate.month,
        initialDate.day,
      ),
      firstDate: today,
      lastDate: DateTime(now.year + 2),
      helpText: 'اختر تاريخ بداية التوليد',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );

    if (selected == null || !mounted) return;

    setState(() {
      _startDate = DateTime(selected.year, selected.month, selected.day);
    });
  }

  Future<void> _chooseTime({required bool isStart}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      helpText: isStart ? 'اختر وقت بداية الدوام' : 'اختر وقت نهاية الدوام',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);

        return MediaQuery(
          data: mediaQuery.copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  Future<void> _generate() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_weekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر يوم عمل واحدًا على الأقل')),
      );
      return;
    }

    final days = int.tryParse(_daysController.text.trim());
    final sessionMinutes = int.tryParse(_sessionController.text.trim());

    if (days == null || days < 1 || days > 90) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عدد الأيام يجب أن يكون بين 1 و90')),
      );
      return;
    }

    if (sessionMinutes == null ||
        sessionMinutes <= 0 ||
        sessionMinutes > 1440) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('مدة الجلسة يجب أن تكون بين 1 و1440 دقيقة'),
        ),
      );
      return;
    }

    final startMinutes = _timeToMinutes(_startTime);
    final endMinutes = _timeToMinutes(_endTime);

    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('وقت النهاية يجب أن يكون بعد وقت البداية'),
        ),
      );
      return;
    }

    if (sessionMinutes > endMinutes - startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'مدة الجلسة أكبر من الفترة المتاحة بين بداية الدوام ونهايته',
          ),
        ),
      );
      return;
    }

    setState(() => _generating = true);

    try {
      final count = await widget.slotsService.generateSlots(
        doctorId: widget.doctorId,
        weekdays: _weekdays.toList()..sort(),
        startDate: _startDate,
        daysToGenerate: days,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        sessionMinutes: sessionMinutes,
      );

      if (!mounted) return;

      Navigator.of(context).pop(count);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر إنشاء المواعيد: $e')));

      setState(() => _generating = false);
    }
  }

  Widget _timePickerField({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: _generating ? null : onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        alignment: Alignment.centerRight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(
                  _formatTime(time),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.access_time),
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      enabled: !_generating,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.numbers),
      ),
      validator: (value) {
        if (value == null || int.tryParse(value.trim()) == null) {
          return 'أدخل رقمًا صحيحًا';
        }

        return null;
      },
    );
  }

  Widget _buildWeekdaySelector() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'أيام العمل',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'اختر الأيام التي تريد إنشاء المواعيد فيها',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _weekdayNames.entries.map((entry) {
            final selected = _weekdays.contains(entry.key);

            return FilterChip(
              label: Text(entry.value),
              selected: selected,
              showCheckmark: true,
              onSelected: _generating
                  ? null
                  : (value) {
                      setState(() {
                        if (value) {
                          _weekdays.add(entry.key);
                        } else {
                          _weekdays.remove(entry.key);
                        }
                      });
                    },
              selectedColor: colors.primaryContainer,
              checkmarkColor: colors.onPrimaryContainer,
            );
          }).toList(),
        ),
        if (_weekdays.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'يجب اختيار يوم واحد على الأقل',
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Icon(Icons.auto_awesome, size: 38, color: colors.primary),
              const SizedBox(height: 8),
              Text(
                'إنشاء المواعيد تلقائيًا',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'الطبيب: ${widget.doctorName}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),

              // تاريخ بداية التوليد
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(Icons.calendar_month, color: colors.primary),
                  title: const Text('تاريخ بداية التوليد'),
                  subtitle: Text(
                    _formatDate(_startDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: _generating ? null : _chooseStartDate,
                ),
              ),

              const SizedBox(height: 22),

              // أيام العمل
              _buildWeekdaySelector(),

              const SizedBox(height: 22),

              // أوقات الدوام
              Text(
                'وقت الدوام',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              _timePickerField(
                label: 'بداية الدوام',
                time: _startTime,
                icon: Icons.play_circle_outline,
                onTap: () => _chooseTime(isStart: true),
              ),

              const SizedBox(height: 10),

              _timePickerField(
                label: 'نهاية الدوام',
                time: _endTime,
                icon: Icons.stop_circle_outlined,
                onTap: () => _chooseTime(isStart: false),
              ),

              const SizedBox(height: 22),

              // مدة الجلسة
              _numberField(
                controller: _sessionController,
                label: 'مدة الجلسة بالدقائق',
                hint: '60',
              ),

              const SizedBox(height: 14),

              // عدد الأيام
              _numberField(
                controller: _daysController,
                label: 'عدد الأيام المراد توليد المواعيد خلالها',
                hint: '30',
              ),

              const SizedBox(height: 8),

              Text(
                'يمكن تحديد فترة من يوم واحد إلى 90 يومًا.',
                style: Theme.of(context).textTheme.bodySmall,
              ),

              const SizedBox(height: 22),

              FilledButton.icon(
                onPressed: _generating ? null : _generate,
                icon: _generating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  _generating ? 'جارٍ إنشاء المواعيد...' : 'إنشاء المواعيد',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
