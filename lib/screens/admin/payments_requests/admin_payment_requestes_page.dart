import 'package:flutter/material.dart';

import '../../../models/paymint_request_model.dart';
import '../../../services/paymint_requests_services.dart';

class AdminPaymentRequestsPage extends StatefulWidget {
  const AdminPaymentRequestsPage({super.key});

  @override
  State<AdminPaymentRequestsPage> createState() =>
      _AdminPaymentRequestsPageState();
}

class _AdminPaymentRequestsPageState extends State<AdminPaymentRequestsPage> {
  final PaymentRequestsService _service = PaymentRequestsService();

  bool _isUpdating = false;
  String? _updatingRequestId;

  Future<void> _updateRequestStatus({
    required PaymentRequestModel request,
    required String status,
  }) async {
    if (_isUpdating) return;

    final isConfirmed = status == 'confirmed';

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isConfirmed ? 'تأكيد طلب الدفع' : 'رفض طلب الدفع'),
        content: Text(
          isConfirmed
              ? 'هل راجعت الإيصال وتأكدت من استلام المبلغ؟'
              : 'هل أنت متأكد من رفض طلب الدفع هذا؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isConfirmed ? 'تأكيد' : 'رفض الطلب'),
          ),
        ],
      ),
    );

    if (shouldContinue != true || !mounted) return;

    setState(() {
      _isUpdating = true;
      _updatingRequestId = request.id;
    });

    try {
      await _service.updatePaymentRequestStatus(
        requestId: request.id,
        status: status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isConfirmed ? 'تم تأكيد طلب الدفع.' : 'تم رفض طلب الدفع.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر تحديث الطلب: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
          _updatingRequestId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلبات الدفع'), centerTitle: true),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: StreamBuilder<List<PaymentRequestModel>>(
          stream: _service.allPaymentRequestsStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildMessage(
                icon: Icons.error_outline,
                message: 'حدث خطأ أثناء تحميل طلبات الدفع.',
                details: snapshot.error.toString(),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final requests = snapshot.data ?? [];

            if (requests.isEmpty) {
              return _buildMessage(
                icon: Icons.receipt_long_outlined,
                message: 'لا توجد طلبات دفع حتى الآن.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];

                return _buildRequestCard(request);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestCard(PaymentRequestModel request) {
    final isPending = request.status == 'pending';
    final isConfirmed = request.status == 'confirmed';

    final statusText = isPending
        ? 'قيد المراجعة'
        : isConfirmed
        ? 'تم التأكيد'
        : request.status == 'rejected'
        ? 'مرفوض'
        : request.status;

    final statusColor = isPending
        ? Colors.orange
        : isConfirmed
        ? Colors.green
        : Colors.red;

    final isThisRequestUpdating =
        _isUpdating && _updatingRequestId == request.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: Color(0xFF7C9885),
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    request.doctorName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _infoRow('التخصص', request.specialty),
            _infoRow('التاريخ', request.date),
            _infoRow('الوقت', '${request.startTime} - ${request.endTime}'),
            _infoRow('المبلغ', '${request.price}'),
            _infoRow('معرّف المستخدم', request.userId),
            const SizedBox(height: 14),
            const Text(
              'إيصال الدفع',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            _buildReceipt(request.receiptUrl),
            const SizedBox(height: 16),
            if (isPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isUpdating
                          ? null
                          : () => _updateRequestStatus(
                              request: request,
                              status: 'rejected',
                            ),
                      icon: const Icon(Icons.close),
                      label: const Text('رفض'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isUpdating
                          ? null
                          : () => _updateRequestStatus(
                              request: request,
                              status: 'confirmed',
                            ),
                      icon: isThisRequestUpdating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('قبول الدفع'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              '$title:',
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }

  Widget _buildReceipt(String receiptUrl) {
    if (receiptUrl.trim().isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'لم يتم إرفاق صورة إيصال.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return InkWell(
      onTap: () => _showReceipt(receiptUrl),
      child: Container(
        width: double.infinity,
        height: 220,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          receiptUrl,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.broken_image_outlined, size: 40),
                  SizedBox(height: 8),
                  Text('تعذر تحميل صورة الإيصال'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showReceipt(String receiptUrl) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: InteractiveViewer(
          child: Image.network(
            receiptUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('تعذر تحميل صورة الإيصال.'),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    String? details,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (details != null) ...[
              const SizedBox(height: 12),
              SelectableText(
                details,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
