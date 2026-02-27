import 'package:flutter/material.dart';
import '../models/vendor.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';
import 'preview_screen.dart';

class DailyCollectionScreen extends StatefulWidget {
  final Vendor vendor;
  final double? preFilledAmount;

  const DailyCollectionScreen({
    super.key,
    required this.vendor,
    this.preFilledAmount,
  });

  @override
  State<DailyCollectionScreen> createState() => _DailyCollectionScreenState();
}

class _DailyCollectionScreenState extends State<DailyCollectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  final _transactionIdController = TextEditingController();
  String _paymentType = 'cash';

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.preFilledAmount?.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }
    if (_paymentType == 'online') {
      final tid = _transactionIdController.text.trim();
      if (tid.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter transaction ID for online payment')),
        );
        return;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
          type: PreviewType.tax,
          vendor: widget.vendor,
          amount: amount,
          paymentType: _paymentType,
          transactionId: _paymentType == 'online'
              ? _transactionIdController.text.trim()
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GradientAppBar(
        title: 'Tax Collection',
        subtitle: widget.vendor.vendorName,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Amount to collect',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Amount (GH¢)',
                        hintText: '0.00',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Enter amount';
                        final n = double.tryParse(v.trim());
                        if (n == null || n <= 0) return 'Enter a valid amount';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Payment Type',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'cash',
                          label: Text('Cash'),
                          icon: Icon(Icons.money),
                        ),
                        ButtonSegment(
                          value: 'card',
                          label: Text('Card'),
                          icon: Icon(Icons.credit_card),
                        ),
                        ButtonSegment(
                          value: 'online',
                          label: Text('Online'),
                          icon: Icon(Icons.phone_android),
                        ),
                      ],
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.resolveWith<Color>(
                          (states) {
                            if (states.contains(MaterialState.selected)) {
                              return Colors.white;
                            }
                            return Colors.black87;
                          },
                        ),
                      ),
                      selected: {_paymentType},
                      onSelectionChanged: (s) => setState(() => _paymentType = s.first),
                    ),
                    if (_paymentType == 'online') ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _transactionIdController,
                        decoration: const InputDecoration(
                          labelText: 'Transaction ID',
                          hintText: 'Enter online transaction reference',
                        ),
                        validator: _paymentType == 'online'
                            ? (v) => (v == null || v.trim().isEmpty)
                                ? 'Required for online payment'
                                : null
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.verified_user, size: 20),
                label: const Text('Review Payment'),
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
      ),
    );
  }
}
