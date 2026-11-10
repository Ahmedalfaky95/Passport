import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/my_button.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nationalId = TextEditingController();
  final _nationalIdAgain = TextEditingController();
  final _phone = TextEditingController();
  final _phoneAgain = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [
      _nationalId,
      _nationalIdAgain,
      _phone,
      _phoneAgain,
      _email,
      _password
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.instance.register(
        nationalId: _nationalId.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      showMessage(context, 'Account created. You can log in now.');
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('OPEN NEW ACCOUNT')),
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
                Text('Welcome', style: TextStyle(fontSize: 40, color: color)),
                Text('Register now and get your passport online',
                    style: TextStyle(fontSize: 18, color: color)),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nationalId,
                  label: 'National ID',
                  icon: Icons.badge,
                  keyboardType: TextInputType.number,
                  validator: (v) => Validators.digits(v, 'National ID'),
                ),
                AppTextField(
                  controller: _nationalIdAgain,
                  label: 'Confirm National ID',
                  icon: Icons.badge,
                  keyboardType: TextInputType.number,
                  validator: (v) => v?.trim() != _nationalId.text.trim()
                      ? 'National ID does not match'
                      : null,
                ),
                AppTextField(
                  controller: _phone,
                  label: 'Phone number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                AppTextField(
                  controller: _phoneAgain,
                  label: 'Confirm phone number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v?.trim() != _phone.text.trim()
                      ? 'Phone number does not match'
                      : null,
                ),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  controller: _password,
                  label: 'Password',
                  icon: Icons.lock,
                  obscureText: _hidePassword,
                  validator: Validators.password,
                  suffix: IconButton(
                    icon: Icon(
                        _hidePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                MyButton(
                    title: 'Register', loading: _loading, onPressed: _register),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
