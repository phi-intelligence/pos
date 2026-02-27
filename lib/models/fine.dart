/// Represents a fine record.
class Fine {
  final String id;
  final double amount;
  final String description;
  final String photoPath;
  final String date;

  const Fine({
    required this.id,
    required this.amount,
    required this.description,
    this.photoPath = '',
    required this.date,
  });

  factory Fine.fromJson(Map<String, dynamic> json) {
    return Fine(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      photoPath: json['photoPath'] as String? ?? '',
      date: json['date'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'photoPath': photoPath,
      'date': date,
    };
  }
}
