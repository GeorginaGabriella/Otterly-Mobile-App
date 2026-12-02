import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../models/lost_found_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lost_found_provider.dart';
import '../../widgets/lost_found/report_image_picker.dart';

class CreateReportScreen extends ConsumerStatefulWidget {
  final LostFoundModel? report;

  const CreateReportScreen({super.key, this.report});

  @override
  ConsumerState<CreateReportScreen> createState() =>
      _CreateReportScreenState();
}

class _CreateReportScreenState extends ConsumerState<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();

  String _type = 'Lost';
  String _category = 'Electronics';
  String _date = '';
  String? _imagePath;
  bool _isSaving = false;

  final List<String> _categories = [
    'Electronics',
    'Documents',
    'Wallet',
    'Bag',
    'Clothing',
    'Accessories',
    'Books',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final report = widget.report;

    if (report != null) {
      _titleController.text = report.title;
      _descriptionController.text = report.description;
      _locationController.text = report.location;
      _contactController.text = report.contact;
      _type = report.type;
      _category = report.category;
      _date = report.date;
      _imagePath = report.imagePath;
    } else {
      _date = DateTime.now().toString().split(' ')[0];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.pink,
            onPrimary: AppColors.white,
            surface: AppColors.background,
            onSurface: AppColors.textDark,
          ),
        ),
        child: child!,
      ),
    );

    if (selected != null) {
      setState(() {
        _date = selected.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveReport() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authProvider);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final oldReport = widget.report;

      final report = LostFoundModel(
        id: oldReport?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _type,
        category: _category,
        location: _locationController.text.trim(),
        date: _date,
        imagePath: _imagePath ?? '',
        ownerId: oldReport?.ownerId ?? user.id,
        ownerName: oldReport?.ownerName ?? user.fullName,
        ownerEmail: oldReport?.ownerEmail ?? user.email,
        contact: _contactController.text.trim(),
        status: oldReport?.status ?? 'Active',
        createdAt: oldReport?.createdAt ?? DateTime.now(),
      );

      if (oldReport == null) {
        await ref.read(lostFoundProvider.notifier).addReport(report);
      } else {
        await ref.read(lostFoundProvider.notifier).updateReport(report);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            oldReport == null
                ? 'Report successfully published!'
                : 'Report successfully updated!',
          ),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save report: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.burgundy),
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.pink, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.report != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.burgundy,
        elevation: 0,
        title: Text(isEditing ? 'Edit Report' : 'Create Report'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Report Type',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _typeButton('Lost', Icons.search_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _typeButton('Found', Icons.check_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'Item Photo',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ReportImagePicker(
                imagePath: _imagePath,
                onImageSelected: (path) {
                  setState(() => _imagePath = path);
                },
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _titleController,
                decoration: _decoration('Item Name', Icons.inventory_2_outlined),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter item name'
                        : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: _decoration('Category', Icons.category_outlined),
                items: _categories
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: _decoration(
                  'Description',
                  Icons.description_outlined,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter description'
                        : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _locationController,
                decoration: _decoration(
                  'Campus Location',
                  Icons.location_on_outlined,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter location'
                        : null,
              ),
              const SizedBox(height: 15),
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(13),
                child: InputDecorator(
                  decoration: _decoration(
                    'Date',
                    Icons.calendar_today_outlined,
                  ),
                  child: Text(_date),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _contactController,
                keyboardType: TextInputType.text,
                decoration: _decoration(
                  'Contact Information',
                  Icons.contact_mail_outlined,
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter contact information'
                        : null,
              ),
              const SizedBox(height: 25),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.pink,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: AppColors.white,
                        )
                      : Text(
                          isEditing ? 'Save Changes' : 'Publish Report',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String type, IconData icon) {
    final selected = _type == type;

    return OutlinedButton.icon(
      onPressed: () => setState(() => _type = type),
      icon: Icon(icon),
      label: Text(type),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            selected ? AppColors.white : AppColors.burgundy,
        backgroundColor:
            selected ? AppColors.pink : AppColors.white,
        side: BorderSide(
          color: selected ? AppColors.pink : AppColors.border,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    );
  }
}
