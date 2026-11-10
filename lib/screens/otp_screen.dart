import 'package:flutter/material.dart';

import '../widgets/common.dart';
import '../widgets/my_button.dart';
import 'reset_password_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phone,
    required this.expectedCode,
    this.showCode = false,
  });

  final String phone;
  final String expectedCode;
  final bool showCode;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResetPasswordScreen(phone: widget.phone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('VERIFICATION CODE')),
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
                Text('Enter the code sent to ${widget.phone}',
                    style: TextStyle(fontSize: 18, color: color)),
                if (widget.showCode)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Demo mode — your code is ${widget.expectedCode}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _code,
                  label: 'Code',
                  icon: Icons.sms,
                  keyboardType: TextInputType.number,
                  validator: (v) => v?.trim() == widget.expectedCode
                      ? null
                      : 'The code is incorrect',
                ),
                MyButton(title: 'Verify', onPressed: _verify),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
