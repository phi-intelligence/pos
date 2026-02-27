import '../screens/receipt_screen.dart';

/// Data passed from Preview through POS and Payment Confirmed to Receipt.
class ReceiptPayload {
  final ReceiptType type;
  final String vendorName;
  final String registrationId;
  final String receiptId;
  final double amount;
  final String? paymentType;
  final String? transactionId;
  final String? description;

  const ReceiptPayload({
    required this.type,
    required this.vendorName,
    required this.registrationId,
    required this.receiptId,
    required this.amount,
    this.paymentType,
    this.transactionId,
    this.description,
  });
}
