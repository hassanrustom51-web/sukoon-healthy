import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/paymint_requests_services.dart';
import 'widgets/app_card.dart';
import 'widgets/app_colors.dart';

class PaymentPage extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String price;
  final String slotId;
  final String date;
  final String startTime;
  final String endTime;

  const PaymentPage({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.price,
    required this.slotId,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final PaymentRequestsService _paymentService = PaymentRequestsService();

  File? _receiptFile;
  bool _isSending = false;

  // ============================================================
  // اختيار صورة الإيصال
  // ============================================================

  Future<void> _pickReceipt() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (pickedFile == null) {
        return;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _receiptFile = File(pickedFile.path);
      });
    } catch (e, st) {
      debugPrint('❌ PICK RECEIPT ERROR: $e');
      debugPrintStack(stackTrace: st);

      if (!mounted) {
        return;
      }

      _showMessage('تعذر اختيار صورة الإيصال');
    }
  }

  // ============================================================
  // إرسال طلب الحجز والدفع
  // ============================================================

  Future<void> _submitPaymentRequest() async {
    if (_receiptFile == null) {
      _showMessage('يرجى إرفاق صورة إيصال الدفع أولاً');
      return;
    }

    if (_isSending) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      debugPrint('🔥 PAYMENT REQUEST START');
      debugPrint('🔥 DOCTOR ID: ${widget.doctorId}');
      debugPrint('🔥 DOCTOR NAME: ${widget.doctorName}');
      debugPrint('🔥 SLOT ID: ${widget.slotId}');
      debugPrint('🔥 DATE: ${widget.date}');
      debugPrint('🔥 TIME: ${widget.startTime} - ${widget.endTime}');
      debugPrint('🔥 PRICE: ${widget.price}');

      final String requestId = await _paymentService.createPaymentRequest(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        specialty: widget.specialty,
        slotId: widget.slotId,
        date: widget.date,
        startTime: widget.startTime,
        endTime: widget.endTime,
        price: widget.price,
        receiptFile: _receiptFile!,
      );

      debugPrint('🔥 PAYMENT REQUEST CREATED: $requestId');

      if (!mounted) {
        return;
      }

      setState(() {
        _isSending = false;
      });

      await _showSuccessDialog();
    } catch (e, st) {
      debugPrint('❌ PAYMENT REQUEST ERROR: $e');
      debugPrintStack(stackTrace: st);

      if (!mounted) {
        return;
      }

      setState(() {
        _isSending = false;
      });

      _showMessage(_cleanErrorMessage(e));
    }
  }

  // ============================================================
  // رسالة النجاح
  // ============================================================

  Future<void> _showSuccessDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تم إرسال الطلب',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'تم إرسال طلب الحجز وإيصال الدفع بنجاح.\n\n'
            'الطلب الآن قيد المراجعة من الإدارة، '
            'وسيتم تأكيد الحجز بعد مراجعة عملية الدفع.',
            style: TextStyle(color: AppColors.textPrimary, height: 1.5),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('حسنًا'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  // ============================================================
  // تنظيف رسالة الخطأ
  // ============================================================

  String _cleanErrorMessage(Object error) {
    final String message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }

    return 'حدث خطأ أثناء إرسال طلب الحجز';
  }

  // ============================================================
  // عرض رسالة
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================================
  // الواجهة الرئيسية
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الدفع'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBookingSummary(),

            const SizedBox(height: 20),

            _buildPaymentCard(),

            const SizedBox(height: 20),

            _buildReceiptCard(),

            const SizedBox(height: 16),

            Text(
              'سيتم مراجعة إيصال الدفع من الإدارة قبل تأكيد الحجز.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.primaryDark, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // تفاصيل الحجز
  // ============================================================

  Widget _buildBookingSummary() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تفاصيل الحجز',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _infoRow('الطبيب', widget.doctorName),
          _infoRow('التخصص', widget.specialty),
          _infoRow('التاريخ', widget.date),
          _infoRow('الوقت', '${widget.startTime} - ${widget.endTime}'),
          _infoRow('المبلغ', '${widget.price} جنيه'),

          const SizedBox(height: 4),

          Text(
            'سيتم حجز الموعد لهذا الطبيب بعد مراجعة الدفع.',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بطاقة الدفع
  // ============================================================

  Widget _buildPaymentCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'طريقة الدفع',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.qr_code_2_rounded,
                  size: 60,
                  color: AppColors.primaryDark,
                ),

                const SizedBox(height: 10),

                Text(
                  'رمز الدفع',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'استخدم رمز الدفع الموضح أدناه لإتمام عملية الدفع.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 16),

                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/barcode.png',
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'تعذر تحميل رمز الدفع',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'المبلغ المطلوب',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${widget.price} جنيه',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بطاقة إيصال الدفع
  // ============================================================

  Widget _buildReceiptCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إيصال الدفع',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'بعد إتمام الدفع، أرفق صورة واضحة من إيصال الدفع.',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          if (_receiptFile != null) ...[
            _buildReceiptPreview(),

            const SizedBox(height: 12),
          ],

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSending ? null : _pickReceipt,
              icon: Icon(
                _receiptFile == null
                    ? Icons.upload_file_rounded
                    : Icons.change_circle_outlined,
              ),
              label: Text(
                _receiptFile == null ? 'إرفاق إيصال الدفع' : 'تغيير الإيصال',
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSending ? null : _submitPaymentRequest,
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSending ? 'جاري إرسال الطلب...' : 'إرسال طلب الحجز',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // معاينة الإيصال
  // ============================================================

  Widget _buildReceiptPreview() {
    final File? receiptFile = _receiptFile;

    if (receiptFile == null) {
      return const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 350),
        width: double.infinity,
        color: AppColors.primaryLight,
        child: Image.file(
          receiptFile,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox(
              height: 180,
              child: Center(child: Text('تعذر عرض صورة الإيصال')),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // صف معلومات
  // ============================================================

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
}
