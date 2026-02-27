import 'dart:io';
import 'package:flutter/material.dart';
import '../models/vendor.dart';
import '../theme.dart';

class VendorPreviewScreen extends StatelessWidget {
  final Vendor vendor;

  const VendorPreviewScreen({super.key, required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLightBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDarkBlue,
        title: const Text('Vendor Registered'),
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
            if (vendor.photoPath.isNotEmpty && File(vendor.photoPath).existsSync())
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(vendor.photoPath),
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            if (vendor.photoPath.isNotEmpty && File(vendor.photoPath).existsSync())
              const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('Registration ID', vendor.registrationId),
                    _row('Vendor Name', vendor.vendorName),
                    _row('Owner Name', vendor.ownerName),
                    _row('Phone', vendor.phone),
                    if (vendor.alternatePhone.isNotEmpty)
                      _row('Alternate Phone', vendor.alternatePhone),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Vendor registered successfully. You can now search and select this vendor for tax or fine collection.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.check, size: 20),
              label: const Text('Done'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDarkBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
