import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/vendor.dart';
import '../models/collection.dart';
import '../models/fine.dart';

const String _dbFileName = 'vendors.json';
const String _assetPath = 'assets/data/vendors.json';

/// Fallback seed data when asset or on-disk file is missing/empty/invalid.
Map<String, dynamic> _defaultData() => {
      'vendors': [
        {
          'registrationId': 'GH-2026-0001',
          'vendorName': "Kwame's Provisions",
          'ownerName': 'Kwame Asante',
          'phone': '0241234567',
          'alternatePhone': '',
          'photoPath': '',
          'taxDue': 120.0,
          'collections': [],
          'fines': [],
        },
      ],
      'dashboard': {
        'dailyCollection': 1250.0,
        'monthlyCollection': 38500.0,
        'collectedCount': 47,
      },
    };

class DatabaseService extends ChangeNotifier {
  Map<String, dynamic> _data = {};
  String? _dbPath;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    final dir = await getApplicationDocumentsDirectory();
    _dbPath = '${dir.path}/$_dbFileName';
    final file = File(_dbPath!);

    bool loaded = false;
    if (await file.exists()) {
      final contents = await file.readAsString();
      if (contents.trim().isNotEmpty) {
        try {
          _data = jsonDecode(contents) as Map<String, dynamic>;
          loaded = true;
        } catch (_) {
          // Invalid JSON, fall through to asset or default
        }
      }
    }

    if (!loaded) {
      try {
        final asset = await rootBundle.loadString(_assetPath);
        if (asset.trim().isNotEmpty) {
          _data = jsonDecode(asset) as Map<String, dynamic>;
          loaded = true;
        }
      } catch (_) {
        // Asset missing or invalid
      }
    }

    if (!loaded) {
      _data = _defaultData();
    }

    await _save();
    _initialized = true;
  }

  Future<void> _save() async {
    if (_dbPath == null) return;
    final file = File(_dbPath!);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(_data));
  }

  List<Vendor> getVendors() {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    return list
        .map((e) => Vendor.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Vendor? getVendorById(String registrationId) {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    for (final e in list) {
      final map = e as Map<String, dynamic>;
      if (map['registrationId'] == registrationId) {
        return Vendor.fromJson(map);
      }
    }
    return null;
  }

  Map<String, dynamic> getDashboard() {
    return Map<String, dynamic>.from(
      _data['dashboard'] as Map<dynamic, dynamic>? ?? {},
    );
  }

  Future<void> addVendor(Vendor vendor) async {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    list.add(vendor.toJson());
    _data['vendors'] = list;
    await _save();
    notifyListeners();
  }

  String _nextRegistrationId() {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    int max = 0;
    for (final e in list) {
      final map = e as Map<String, dynamic>;
      final id = map['registrationId'] as String? ?? '';
      final match = RegExp(r'GH-\d{4}-(\d+)').firstMatch(id);
      if (match != null) {
        final n = int.tryParse(match.group(1) ?? '0') ?? 0;
        if (n > max) max = n;
      }
    }
    final year = DateTime.now().year;
    return 'GH-$year-${(max + 1).toString().padLeft(4, '0')}';
  }

  String generateRegistrationId() => _nextRegistrationId();

  Future<void> addCollection(String registrationId, Collection collection) async {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    for (var i = 0; i < list.length; i++) {
      final map = list[i] as Map<String, dynamic>;
      if (map['registrationId'] == registrationId) {
        final collections = map['collections'] as List<dynamic>? ?? [];
        collections.add(collection.toJson());
        map['collections'] = collections;
        list[i] = map;
        break;
      }
    }
    _data['vendors'] = list;
    final dash = _data['dashboard'] as Map<String, dynamic>? ?? {};
    dash['dailyCollection'] = (dash['dailyCollection'] as num? ?? 0) + collection.amount;
    dash['monthlyCollection'] = (dash['monthlyCollection'] as num? ?? 0) + collection.amount;
    dash['collectedCount'] = (dash['collectedCount'] as int? ?? 0) + 1;
    _data['dashboard'] = dash;
    await _save();
    notifyListeners();
  }

  Future<void> addFine(String registrationId, Fine fine) async {
    final list = _data['vendors'] as List<dynamic>? ?? [];
    for (var i = 0; i < list.length; i++) {
      final map = list[i] as Map<String, dynamic>;
      if (map['registrationId'] == registrationId) {
        final fines = map['fines'] as List<dynamic>? ?? [];
        fines.add(fine.toJson());
        map['fines'] = fines;
        list[i] = map;
        break;
      }
    }
    _data['vendors'] = list;
    final dash = _data['dashboard'] as Map<String, dynamic>? ?? {};
    dash['dailyCollection'] = (dash['dailyCollection'] as num? ?? 0) + fine.amount;
    dash['monthlyCollection'] = (dash['monthlyCollection'] as num? ?? 0) + fine.amount;
    dash['collectedCount'] = (dash['collectedCount'] as int? ?? 0) + 1;
    _data['dashboard'] = dash;
    await _save();
    notifyListeners();
  }
}
