import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../theme/app_theme.dart';
import '../widgets/v3_components.dart';
import '../services/auth_service.dart';
import 'main_navigation.dart';
import 'admin_dashboard_screen.dart';
import 'driver_dashboard_screen.dart';

/// V3 · Pro Travel App Sign-In screen matching Figma frame "01 Sign in"
class LoginScreen extends StatefulWidget {
  final bool returnOnSuccess;

  const LoginScreen({super.key, this.returnOnSuccess = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _googleLoading = false;

  Future<void> _handleGoogleSignIn() async {
    if (_googleLoading) return;
    setState(() => _googleLoading = true);
    try {
      final clientId = await AuthService.getGoogleClientId();
      if (clientId.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not fetch Google Client ID from backend.'),
            ),
          );
        }
        return;
      }

      // On Android, pass the Web Client ID as serverClientId (passing clientId triggers ApiException: 10)
      final googleSignIn = GoogleSignIn(
        clientId: kIsWeb ? clientId : null,
        serverClientId: kIsWeb ? null : clientId,
        scopes: const ['email', 'profile'],
      );
      final account = await googleSignIn.signIn();
      if (account == null) return; // user cancelled

      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Google did not return an ID token. Check OAuth authorized origins.',
              ),
            ),
          );
        }
        return;
      }

      final res = await AuthService.signInWithGoogle(idToken);
      if (!mounted) return;
      if (res['success'] == true) {
        _goHome(res['user']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message']?.toString() ?? 'Google sign-in failed.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google Sign-In error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  void _goHome([Map<String, dynamic>? user]) {
    if (widget.returnOnSuccess) {
      Navigator.pop(context, true);
      return;
    }
    final role = user?['role'];
    if (role == 'admin') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        (route) => false,
      );
      return;
    }
    if (role == 'driver') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DriverDashboardScreen()),
        (route) => false,
      );
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  void _openAuthSheet({required bool isRegister}) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool loading = false;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.v3Divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isRegister ? 'Create your account' : 'Continue with phone / email',
                      style: AppTheme.inter(22, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    if (isRegister) ...[
                      V3InputField(
                        label: 'Full name',
                        hint: 'Enter your name',
                        controller: nameCtrl,
                      ),
                      const SizedBox(height: 10),
                      V3InputField(
                        label: 'Phone number',
                        hint: '+91 98648 20229',
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                    ],
                    V3InputField(
                      label: isRegister ? 'Email address' : 'Email or phone',
                      hint: 'you@example.com',
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 10),
                    V3InputField(
                      label: 'Password',
                      hint: 'Enter password',
                      controller: passCtrl,
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style: AppTheme.inter(13, color: AppTheme.errorText),
                      ),
                    ],
                    const SizedBox(height: 18),
                    V3PrimaryButton(
                      label: isRegister ? 'Register & continue' : 'Continue',
                      loading: loading,
                      onPressed: () async {
                        final email = emailCtrl.text.trim();
                        final pass = passCtrl.text.trim();
                        if (email.isEmpty || pass.isEmpty) {
                          setSheetState(() => error = 'Please enter your details.');
                          return;
                        }
                        setSheetState(() {
                          loading = true;
                          error = null;
                        });
                        try {
                          Map<String, dynamic> res;
                          if (isRegister) {
                            res = await AuthService.register(
                              nameCtrl.text.trim(),
                              email,
                              pass,
                              phoneCtrl.text.trim(),
                              'user',
                            );
                          } else {
                            res = await AuthService.login(email, pass, 'user');
                          }
                          if (res['success'] == true) {
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) _goHome(res['user']);
                          } else {
                            setSheetState(() {
                              error = res['message']?.toString() ?? 'Authentication failed.';
                            });
                          }
                        } catch (e) {
                          setSheetState(() => error = 'Unable to connect. Try browsing as guest.');
                        } finally {
                          setSheetState(() => loading = false);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    V3SecondaryButton(
                      label: 'Continue as guest',
                      onPressed: () {
                        Navigator.pop(ctx);
                        _goHome();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final heroH = (screenH * 0.54).clamp(320.0, 480.0);

    return Scaffold(
      backgroundColor: AppTheme.v3White,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top hero image
          SizedBox(
            width: double.infinity,
            height: heroH,
            child: Image.asset(
              'assets/images/figma/dest_assam.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppTheme.v3MapTint),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Go anywhere in\nNortheast India',
                      style: AppTheme.inter(
                        32,
                        weight: FontWeight.w700,
                        color: AppTheme.v3Black,
                        height: 1.18,
                      ),
                    ),
                    const Spacer(),
                    V3PrimaryButton(
                      label: 'Continue with phone',
                      onPressed: () => _openAuthSheet(isRegister: false),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _googleLoading ? null : _handleGoogleSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.v3Surface,
                          foregroundColor: AppTheme.v3Black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _googleLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppTheme.v3Black,
                                ),
                              )
                            : Text(
                                'Continue with Google',
                                style: AppTheme.inter(
                                  16,
                                  weight: FontWeight.w600,
                                  color: AppTheme.v3Black,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: () => _openAuthSheet(isRegister: true),
                        child: Text(
                          'New here? Register',
                          style: AppTheme.inter(
                            14,
                            weight: FontWeight.w600,
                            color: AppTheme.v3Green,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
