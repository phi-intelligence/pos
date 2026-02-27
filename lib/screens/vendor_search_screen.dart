import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/vendor.dart';
import '../theme.dart';
import '../widgets/vendor_card.dart';
import '../widgets/gradient_app_bar.dart';
import 'tax_due_screen.dart';
import 'property_tax_screen.dart';
import 'fine_screen.dart';
import 'add_vendor_screen.dart';
import 'vendor_preview_screen.dart';

enum VendorSearchMode { vendorTax, propertyTax, fine }

class VendorSearchScreen extends StatefulWidget {
  final VendorSearchMode mode;

  const VendorSearchScreen({super.key, required this.mode});

  @override
  State<VendorSearchScreen> createState() => _VendorSearchScreenState();
}

class _VendorSearchScreenState extends State<VendorSearchScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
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

  void _onVendorSelected(Vendor vendor) {
    if (widget.mode == VendorSearchMode.vendorTax) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TaxDueScreen(vendor: vendor),
        ),
      );
    } else if (widget.mode == VendorSearchMode.propertyTax) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PropertyTaxScreen(vendor: vendor),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FineScreen(vendor: vendor),
        ),
      );
    }
  }

  Future<void> _registerNewVendor() async {
    final result = await Navigator.of(context).push<Vendor>(
      MaterialPageRoute(builder: (_) => const AddVendorScreen()),
    );
    if (!mounted || result == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VendorPreviewScreen(vendor: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();
    final vendors = _filter(db.getVendors());
    final title = widget.mode == VendorSearchMode.vendorTax
        ? 'Vendor Tax Collection'
        : widget.mode == VendorSearchMode.propertyTax
            ? 'Property Tax'
            : 'Issue Fine';
    final subtitle = widget.mode == VendorSearchMode.fine
        ? 'Capture violation and issue a fine'
        : 'Search or register vendor at Makola Market';
    final isFine = widget.mode == VendorSearchMode.fine;

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GradientAppBar(
        title: title,
        subtitle: subtitle,
      ),
      body: Column(
        children: [
          if (isFine) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _ChoiceCard(
                      title: 'Existing Vendor',
                      icon: Icons.person_search,
                      color: AppTheme.accentOrange,
                      onTap: () => _searchFocusNode.requestFocus(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ChoiceCard(
                      title: 'Create New Vendor',
                      icon: Icons.add_a_photo,
                      color: AppTheme.accentOrange,
                      onTap: _registerNewVendor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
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
                focusNode: _searchFocusNode,
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by Vendor ID or Vendor Name',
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
          if (!isFine)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _registerNewVendor,
                  icon: const Icon(Icons.person_add, size: 20),
                  label: const Text('Register New Vendor'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryDarkBlue,
                    side: const BorderSide(color: AppTheme.primaryDarkBlue),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          if (!isFine) const SizedBox(height: 8),
          Expanded(
            child: vendors.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty
                          ? 'No vendors registered'
                          : 'No matches found',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: vendors.length,
                    itemBuilder: (context, i) {
                      final vendor = vendors[i];
                      return VendorCard(
                        vendor: vendor,
                        onTap: () => _onVendorSelected(vendor),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
