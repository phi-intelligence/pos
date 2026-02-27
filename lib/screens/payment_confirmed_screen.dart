import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/receipt_payload.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';
import 'receipt_screen.dart';
import 'dashboard_screen.dart';

class PaymentConfirmedScreen extends StatelessWidget {
  final ReceiptPayload payload;

  const PaymentConfirmedScreen({super.key, required this.payload});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GH¢');
    final dateStr = DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.now());
    final cleanId = payload.receiptId.replaceAll('-', '');
    final ref = 'PAYMENT${cleanId.length >= 6 ? cleanId.substring(0, 6).toUpperCase() : cleanId.toUpperCase()}';

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: const GradientAppBar(
        title: 'Payment Confirmed',
        subtitle: 'Funds received successfully',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.accentGreen.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user,
                size: 80,
                color: AppTheme.accentGreen,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Payment Confirmed.',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.primaryDarkBlue,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatter.format(payload.amount),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDarkBlue,
                            ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Received',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.primaryDarkBlue.withValues(alpha: 0.2),
                        child: const Icon(Icons.person, color: AppTheme.primaryDarkBlue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              payload.vendorName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryDarkBlue,
                                  ),
                            ),
                            Text(
                              dateStr,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.category_outlined, size: 20, color: AppTheme.accentGreen),
                      const SizedBox(width: 12),
                      Text(
                        'Retail - Electronics',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 20, color: AppTheme.accentGreen),
                      const SizedBox(width: 12),
                      Text(
                        'Ref: $ref',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReceiptScreen(
                        type: payload.type,
                        vendorName: payload.vendorName,
                        registrationId: payload.registrationId,
                        receiptId: payload.receiptId,
                        amount: payload.amount,
                        paymentType: payload.paymentType,
                        transactionId: payload.transactionId,
                        description: payload.description,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long_rounded, size: 20),
                label: const Text('View Receipt'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurpleEnd,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  (route) => false,
                );
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
