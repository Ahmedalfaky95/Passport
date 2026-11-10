import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/my_button.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.phone});

  final String phone;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.instance.resetPassword(widget.phone, _password.text);
      if (!mounted) return;
      showMessage(context, 'Password changed. Please log in.');
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NEW PASSWORD')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Logo(height: 80),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: 'New password',
                  icon: Icons.lock,
                  obscureText: true,
                  validator: Validators.password,
                ),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirm new password',
                  icon: Icons.lock,
                  obscureText: true,
                  validator: (v) =>
                      v != _password.text ? 'Passwords do not match' : null,
                ),
                MyButton(title: 'Save', loading: _loading, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
