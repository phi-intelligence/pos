import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/vendor.dart';
import '../services/database_service.dart';
import '../theme.dart';
import '../widgets/gradient_app_bar.dart';

class AddVendorScreen extends StatefulWidget {
  const AddVendorScreen({super.key});

  @override
  State<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends State<AddVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vendorNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _marketController = TextEditingController(text: 'Makola Market, Accra Central District');
  final _notesController = TextEditingController();
  String? _photoPath;
  String _businessType = 'Retail';
  final _picker = ImagePicker();

  @override
  void dispose() {
    _vendorNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _marketController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.camera);
    if (file == null || !mounted) return;
    final dir = await getApplicationDocumentsDirectory();
    final name = 'vendor_${const Uuid().v4()}.jpg';
    final saved = File('${dir.path}/$name');
    await saved.writeAsBytes(await file.readAsBytes());
    setState(() => _photoPath = saved.path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final db = context.read<DatabaseService>();
    final registrationId = db.generateRegistrationId();
    final vendor = Vendor(
      registrationId: registrationId,
      vendorName: _vendorNameController.text.trim(),
      ownerName: _ownerNameController.text.trim().isEmpty
          ? _vendorNameController.text.trim()
          : _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      photoPath: _photoPath ?? '',
    );
    await db.addVendor(vendor);
    if (!mounted) return;
    Navigator.of(context).pop(vendor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: const GradientAppBar(
        title: 'New Vendor',
        subtitle: 'Register at Makola Market',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _addPhoto,
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: _photoPath != null
                          ? AppTheme.accentGreen.withValues(alpha: 0.3)
                          : Colors.grey.shade300,
                      width: _photoPath != null ? 2 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photoPath != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(_photoPath!),
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentGreen,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text('Change', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurpleEnd.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.add_a_photo_rounded, size: 40, color: AppTheme.primaryPurpleEnd),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Tap to add vendor photo',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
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
                      'Vendor details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _vendorNameController,
                      decoration: const InputDecoration(
                        labelText: 'Vendor Name',
                        hintText: 'Enter vendor name',
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ownerNameController,
                      decoration: const InputDecoration(
                        labelText: 'Owner Name (optional)',
                        hintText: 'Enter owner name',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter phone number',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(left: 12, right: 8),
                          child: Text('+233', style: TextStyle(fontWeight: FontWeight.w500)),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _businessType,
                      decoration: const InputDecoration(
                        labelText: 'Business Type',
                        hintText: 'Select business type',
                        suffixIcon: Icon(Icons.chevron_right_rounded),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.black87,
                          ),
                      dropdownColor: Colors.white,
                      items: const [
                        DropdownMenuItem(
                          value: 'Retail',
                          child: Text(
                            'Retail',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Wholesale',
                          child: Text(
                            'Wholesale',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Service',
                          child: Text(
                            'Service',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Food & Beverage',
                          child: Text(
                            'Food & Beverage',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _businessType = v ?? 'Retail'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _marketController,
                      decoration: const InputDecoration(
                        labelText: 'Market / Location',
                        hintText: 'e.g. Makola Market, Accra Central',
                        prefixIcon: Icon(Icons.location_on_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Add any notes here...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.person_add_rounded, size: 20),
                label: const Text('Create Provisional Vendor'),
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
