import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/vendor.dart';
import '../models/collection.dart';
import '../models/fine.dart';
import '../models/receipt_payload.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';
import 'receipt_screen.dart';
import '../services/database_service.dart';
import 'pos_mockup_screen.dart';

enum PreviewType { tax, fine }

class PreviewScreen extends StatelessWidget {
  final PreviewType type;
  final Vendor vendor;
  final double amount;
  final String? paymentType;
  final String? transactionId;
  final String? description;
  final String? photoPath;

  const PreviewScreen({
    super.key,
    required this.type,
    required this.vendor,
    required this.amount,
    this.paymentType,
    this.transactionId,
    this.description,
    this.photoPath,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GH¢');
    final isTax = type == PreviewType.tax;
    final title = isTax ? 'Review Tax Payment' : 'Review Fine';

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GradientAppBar(
        title: title,
        subtitle: vendor.vendorName,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.storefront_rounded, color: AppTheme.accentTeal, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vendor.vendorName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TIN: ${vendor.registrationId}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Amount', formatter.format(amount)),
                  if (isTax && paymentType != null)
                    _row('Payment Type', paymentType!.toUpperCase()),
                  if (isTax && transactionId != null && transactionId!.isNotEmpty)
                    _row('Transaction ID', transactionId!),
                  if (!isTax && description != null && description!.isNotEmpty)
                    _row('Description', description!),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _onConfirm(context),
              icon: const Icon(Icons.verified_user, size: 20),
              label: Text(isTax ? 'Confirm & Submit to POS' : 'Confirm Fine'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPurpleEnd,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onConfirm(BuildContext context) async {
    final db = context.read<DatabaseService>();
    final id = const Uuid().v4();
    final date = DateTime.now().toIso8601String();

    if (type == PreviewType.tax) {
      final collection = Collection(
        id: id,
        amount: amount,
        paymentType: paymentType ?? 'cash',
        transactionId: transactionId ?? '',
        date: date,
      );
      await db.addCollection(vendor.registrationId, collection);
    } else {
      final fine = Fine(
        id: id,
        amount: amount,
        description: description ?? '',
        photoPath: photoPath ?? '',
        date: date,
      );
      await db.addFine(vendor.registrationId, fine);
    }

    if (!context.mounted) return;
    final isCard = paymentType == 'card';

    if (isCard) {
      // Card payments (tax and fine) go through POS connection and payment confirmation.
      final payload = ReceiptPayload(
        type: type == PreviewType.tax ? ReceiptType.collection : ReceiptType.fine,
        vendorName: vendor.vendorName,
        registrationId: vendor.registrationId,
        receiptId: id,
        amount: amount,
        paymentType: paymentType,
        transactionId: transactionId,
        description: description,
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PosMockupScreen(payload: payload),
        ),
      );
    } else if (type == PreviewType.tax) {
      // Tax: Cash and Online go directly to receipt.
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReceiptScreen(
            type: ReceiptType.collection,
            vendorName: vendor.vendorName,
            registrationId: vendor.registrationId,
            receiptId: id,
            amount: amount,
            paymentType: paymentType,
            transactionId: transactionId,
            description: description,
          ),
        ),
      );
    } else {
      // Fine: Cash and Online also go directly to receipt.
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReceiptScreen(
            type: ReceiptType.fine,
            vendorName: vendor.vendorName,
            registrationId: vendor.registrationId,
            receiptId: id,
            amount: amount,
            paymentType: paymentType,
            transactionId: transactionId,
            description: description,
          ),
        ),
      );
    }
  }
}
