import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/vendor.dart';
import '../widgets/vendor_card.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';
import 'vendor_detail_screen.dart';
import 'add_vendor_screen.dart';

class VendorListScreen extends StatefulWidget {
  const VendorListScreen({super.key});

  @override
  State<VendorListScreen> createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Vendor> _filter(List<Vendor> vendors) {
    if (_query.trim().isEmpty) return vendors;
    final q = _query.trim().toLowerCase();
    return vendors.where((v) {
      return v.registrationId.toLowerCase().contains(q) ||
          v.vendorName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();
    final vendors = _filter(db.getVendors());

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: const GradientAppBar(
        title: 'Vendors',
        subtitle: 'Browse and manage registered vendors',
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by Registration ID or Vendor Name',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.primaryDarkBlue),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),
          Expanded(
            child: vendors.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? 'No vendors registered' : 'No matches',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    itemCount: vendors.length,
                    itemBuilder: (context, i) {
                      final vendor = vendors[i];
                      return VendorCard(
                        vendor: vendor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VendorDetailScreen(vendor: vendor),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddVendorScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Vendor'),
        backgroundColor: AppTheme.accentBlue,
      ),
    );
  }
}
