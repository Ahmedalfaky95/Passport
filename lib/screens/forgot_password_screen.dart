import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/common.dart';
import '../widgets/my_button.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final phone = _phone.text.trim();
    final code = ApiService.instance.generateOtp();
    final sent = await ApiService.instance.sendOtp(phone, code);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          phone: phone,
          expectedCode: code,
          // In demo mode (no SMS gateway) the code is shown on screen.
          showCode: !sent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('FORGOT PASSWORD')),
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
                Text('Reset your password',
                    style: TextStyle(fontSize: 28, color: color)),
                Text('Enter the phone number of your account',
                    style: TextStyle(fontSize: 16, color: color)),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phone,
                  label: 'Phone number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                MyButton(title: 'Send code', loading: _loading, onPressed: _next),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
