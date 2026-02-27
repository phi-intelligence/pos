import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/vendor.dart';
import '../theme.dart';
import 'daily_collection_screen.dart';

class PropertyTaxScreen extends StatelessWidget {
  final Vendor vendor;

  const PropertyTaxScreen({super.key, required this.vendor});

  static double mockPropertyTax(Vendor v) {
    final hash = v.registrationId.hashCode.abs();
    return 100.0 + (hash % 900); // 100 - 1000 range
  }

  @override
  Widget build(BuildContext context) {
    final amount = mockPropertyTax(vendor);
    final rateableValue = amount * 10;
    final baseTax = amount * 0.7;
    final sanitationLevy = amount * 0.2;
    final penalties = amount * 0.1;
    final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GH¢');

    final idPrefixLength = vendor.registrationId.length.clamp(0, 4);
    final propertyId = 'PROP-${vendor.registrationId.substring(0, idPrefixLength)}';
    final propertyName = "Shop ${vendor.vendorName.split(' ').first}'s Property";

    return Scaffold(
      backgroundColor: AppTheme.backgroundLightBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDarkBlue,
        title: const Text('Property Tax to Pay'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      propertyName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      propertyId,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: AppTheme.accentGreen),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Makola Market, Accra Central District',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Tax Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row(context, 'Rateable Value', formatter.format(rateableValue)),
                    _row(context, 'Base Property Tax', formatter.format(baseTax)),
                    _row(context, 'Sanitation Levy', formatter.format(sanitationLevy)),
                    _row(context, 'Penalties', formatter.format(penalties)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.accentOrange, AppTheme.accentOrange.withValues(alpha: 0.8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        'Total Payable',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    formatter.format(amount),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DailyCollectionScreen(
                      vendor: vendor,
                      preFilledAmount: amount,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.verified_user, size: 20),
              label: const Text('Proceed to Payment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDarkBlue,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

