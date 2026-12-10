import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetLink() {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your registered email address.')),
      );
      return;
    }
    setState(() => _sent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Password recovery guidance prepared for $email. Check your inbox or contact support.'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBrandBanner(height: 112, borderRadius: 24),
              const SizedBox(height: 20),
              Text(
                'Forgot your password?',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'Enter the email linked to your RhinoVoyage account. We’ll help you recover access via your registered email.',
                style: AppTheme.nunito(15, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),
              RhinoLabeledField(
                label: 'Email address',
                controller: _emailController,
                hint: 'you@gmail.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              RhinoPrimaryButton(
                label: _sent ? 'Reset instructions sent' : 'Send reset link',
                onPressed: _sendResetLink,
              ),
              const SizedBox(height: 18),
              const RhinoAssuranceBanner(
                title: 'Check your inbox',
                body:
                    'Open the link in your email to choose a new password. You can also return to sign-in and continue with Google.',
              ),
              const SizedBox(height: 18),
              RhinoSecondaryButton(
                label: 'Back to sign in',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
