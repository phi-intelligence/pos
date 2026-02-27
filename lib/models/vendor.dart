import 'collection.dart';
import 'fine.dart';

/// Represents a registered vendor.
class Vendor {
  final String registrationId;
  final String vendorName;
  final String ownerName;
  final String phone;
  final String alternatePhone;
  final String photoPath;
  final double taxDue;
  final List<Collection> collections;
  final List<Fine> fines;

  const Vendor({
    required this.registrationId,
    required this.vendorName,
    required this.ownerName,
    required this.phone,
    this.alternatePhone = '',
    this.photoPath = '',
    this.taxDue = 0,
    this.collections = const [],
    this.fines = const [],
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    final collectionsList = json['collections'] as List<dynamic>? ?? [];
    final finesList = json['fines'] as List<dynamic>? ?? [];
    return Vendor(
      registrationId: json['registrationId'] as String,
      vendorName: json['vendorName'] as String,
      ownerName: json['ownerName'] as String,
      phone: json['phone'] as String,
      alternatePhone: json['alternatePhone'] as String? ?? '',
      photoPath: json['photoPath'] as String? ?? '',
      taxDue: (json['taxDue'] as num?)?.toDouble() ?? 0,
      collections: collectionsList
          .map((e) => Collection.fromJson(e as Map<String, dynamic>))
          .toList(),
      fines: finesList
          .map((e) => Fine.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registrationId': registrationId,
      'vendorName': vendorName,
      'ownerName': ownerName,
      'phone': phone,
      'alternatePhone': alternatePhone,
      'photoPath': photoPath,
      'taxDue': taxDue,
      'collections': collections.map((e) => e.toJson()).toList(),
      'fines': fines.map((e) => e.toJson()).toList(),
    };
  }

  Vendor copyWith({
    String? registrationId,
    String? vendorName,
    String? ownerName,
    String? phone,
    String? alternatePhone,
    String? photoPath,
    double? taxDue,
    List<Collection>? collections,
    List<Fine>? fines,
  }) {
    return Vendor(
      registrationId: registrationId ?? this.registrationId,
      vendorName: vendorName ?? this.vendorName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      photoPath: photoPath ?? this.photoPath,
      taxDue: taxDue ?? this.taxDue,
      collections: collections ?? this.collections,
      fines: fines ?? this.fines,
    );
  }
}
