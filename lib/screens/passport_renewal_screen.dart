import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/my_button.dart';
import 'request_submitted_dialog.dart';

class PassportRenewalScreen extends StatefulWidget {
  const PassportRenewalScreen({super.key});

  @override
  State<PassportRenewalScreen> createState() => _PassportRenewalScreenState();
}

class _PassportRenewalScreenState extends State<PassportRenewalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldNumber = TextEditingController();
  final _oldDate = TextEditingController();
  String _center = AppConfig.centers.first;
  String _type = AppConfig.passportTypes.first;
  bool _loading = false;

  @override
  void dispose() {
    _oldNumber.dispose();
    _oldDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 5),
      firstDate: DateTime(1980),
      lastDate: now,
    );
    if (picked != null) {
      _oldDate.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final request = await ApiService.instance.submitRenewal(
        oldPassportNumber: _oldNumber.text.trim(),
        oldPassportDate: _oldDate.text,
        center: _center,
        type: _type,
      );
      if (!mounted) return;
      await showRequestSubmittedDialog(context, request);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PASSPORT RENEWAL')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Logo(height: 80),
                const SizedBox(height: 12),
                Text('Enter your old passport details',
                    style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _oldNumber,
                  label: 'Old passport number',
                  icon: Icons.numbers,
                  validator: (v) =>
                      Validators.notEmpty(v, 'Old passport number'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: TextFormField(
                    controller: _oldDate,
                    readOnly: true,
                    onTap: _pickDate,
                    validator: (v) => Validators.notEmpty(v, 'Issue date'),
                    decoration: const InputDecoration(
                      labelText: 'Old passport issue date',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                AppDropdown(
                  label: 'Passport center',
                  icon: Icons.location_city,
                  items: AppConfig.centers,
                  value: _center,
                  onChanged: (v) => setState(() => _center = v),
                ),
                AppDropdown(
                  label: 'Passport type',
                  icon: Icons.book,
                  items: AppConfig.passportTypes,
                  value: _type,
                  onChanged: (v) => setState(() => _type = v),
                ),
                MyButton(title: 'Submit', loading: _loading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
