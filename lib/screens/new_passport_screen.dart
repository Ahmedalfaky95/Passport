import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/my_button.dart';
import 'request_submitted_dialog.dart';

class NewPassportScreen extends StatefulWidget {
  const NewPassportScreen({super.key});

  @override
  State<NewPassportScreen> createState() => _NewPassportScreenState();
}

class _NewPassportScreenState extends State<NewPassportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _third = TextEditingController();
  final _fourth = TextEditingController();
  final _nationalId = TextEditingController();
  final _phone = TextEditingController();
  String _center = AppConfig.centers.first;
  String _type = AppConfig.passportTypes.first;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_first, _second, _third, _fourth, _nationalId, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final request = await ApiService.instance.submitNewPassport(
        firstName: _first.text.trim(),
        secondName: _second.text.trim(),
        thirdName: _third.text.trim(),
        fourthName: _fourth.text.trim(),
        nationalId: _nationalId.text.trim(),
        phone: _phone.text.trim(),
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
      appBar: AppBar(title: const Text('NEW PASSPORT')),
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
                Text('Fill in your details to apply for a new passport',
                    style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _first,
                  label: 'First name',
                  icon: Icons.person,
                  validator: (v) => Validators.notEmpty(v, 'First name'),
                ),
                AppTextField(
                  controller: _second,
                  label: 'Second name',
                  icon: Icons.person,
                  validator: (v) => Validators.notEmpty(v, 'Second name'),
                ),
                AppTextField(
                  controller: _third,
                  label: 'Third name',
                  icon: Icons.person,
                  validator: (v) => Validators.notEmpty(v, 'Third name'),
                ),
                AppTextField(
                  controller: _fourth,
                  label: 'Fourth name',
                  icon: Icons.person,
                  validator: (v) => Validators.notEmpty(v, 'Fourth name'),
                ),
                AppTextField(
                  controller: _nationalId,
                  label: 'National ID',
                  icon: Icons.badge,
                  keyboardType: TextInputType.number,
                  validator: (v) => Validators.digits(v, 'National ID'),
                ),
                AppTextField(
                  controller: _phone,
                  label: 'Phone number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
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
