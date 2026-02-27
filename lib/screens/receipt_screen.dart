import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';
import 'dashboard_screen.dart';

enum ReceiptType { collection, fine }

class ReceiptScreen extends StatelessWidget {
  final ReceiptType type;
  final String vendorName;
  final String registrationId;
  final String receiptId;
  final double amount;
  final String? paymentType;
  final String? transactionId;
  final String? description;

  const ReceiptScreen({
    super.key,
    required this.type,
    required this.vendorName,
    required this.registrationId,
    required this.receiptId,
    required this.amount,
    this.paymentType,
    this.transactionId,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GH¢');
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GradientAppBar(
        title: 'Receipt',
        subtitle: type == ReceiptType.collection ? 'Tax collection' : 'Fine',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco, size: 20, color: AppTheme.accentGreen),
                    const SizedBox(width: 8),
                    Text(
                      'Ghana Revenue Authority',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.primaryDarkBlue,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  type == ReceiptType.collection ? 'Tax Collection Receipt' : 'Fine Receipt',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                  textAlign: TextAlign.center,
                ),
                const Divider(height: 32),
                _row('Receipt No.', receiptId),
                _row('Date', dateFormat.format(DateTime.now())),
                _row('Vendor', vendorName),
                _row('Registration ID', registrationId),
                _row('Amount', formatter.format(amount)),
                if (type == ReceiptType.collection && paymentType != null)
                  _row('Payment Type', paymentType!.toUpperCase()),
                if (type == ReceiptType.collection &&
                    transactionId != null &&
                    transactionId!.isNotEmpty)
                  _row('Transaction ID', transactionId!),
                if (type == ReceiptType.fine &&
                    description != null &&
                    description!.isNotEmpty)
                  _row('Description', description!),
                const SizedBox(height: 24),
                Text(
                  'Thank you for your payment.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const DashboardScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.check, size: 20),
                    label: const Text('Done'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurpleEnd,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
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
}
