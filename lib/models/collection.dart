/// Represents a daily tax collection record.
class Collection {
  final String id;
  final double amount;
  final String paymentType; // 'cash' | 'upi'
  final String transactionId;
  final String date;

  const Collection({
    required this.id,
    required this.amount,
    required this.paymentType,
    this.transactionId = '',
    required this.date,
  });

  factory Collection.fromJson(Map<String, dynamic> json) {
    return Collection(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentType: json['paymentType'] as String? ?? 'cash',
      transactionId: json['transactionId'] as String? ?? '',
      date: json['date'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'paymentType': paymentType,
      'transactionId': transactionId,
      'date': date,
    };
  }
}
