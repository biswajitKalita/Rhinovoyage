import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/auth_service.dart';
import 'main_navigation.dart';
import 'admin_dashboard_screen.dart';
import 'driver_dashboard_screen.dart';
import 'forgot_password_screen.dart';
import 'terms_screen.dart';
import 'privacy_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool initialCreateAccount;
  final bool returnOnSuccess;

  const LoginScreen({
    super.key,
    this.initialCreateAccount = false,
    this.returnOnSuccess = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool _isLogin;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String _selectedRole = 'user'; // 'user', 'driver', 'admin'
  bool _showPartnerRolePicker = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isLogin = !widget.initialCreateAccount;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showToast('Please enter your email address and password.');
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic> result;
    if (_isLogin) {
      result = await AuthService.login(email, password, _selectedRole);
    } else {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      if (name.isEmpty || phone.isEmpty) {
        setState(() => _isLoading = false);
        _showToast('Please fill your full name and contact phone.');
        return;
      }
      result = await AuthService.register(
        name,
        email,
        password,
        phone,
        _selectedRole,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      if (widget.returnOnSuccess && Navigator.canPop(context)) {
        Navigator.pop(context, true);
        return;
      }
      final role = result['user']?['role'] ?? 'user';
      Widget nextScreen = const MainNavigation();
      if (role == 'admin') {
        nextScreen = const AdminDashboardScreen();
      } else if (role == 'driver') {
        nextScreen = const DriverDashboardScreen();
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
        (route) => false,
      );
    } else {
      _showToast(result['message'] ?? 'Authentication failed.');
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _exploreAsGuest() {
    if (widget.returnOnSuccess && Navigator.canPop(context)) {
      Navigator.pop(context, false);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  void _handleGoogleTap() {
    _showToast(
      'Sign in using your Gmail address below, or connect Google Sign-In credentials in Firebase/OAuth config.',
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
              if (_isLogin) ...[
                const RhinoBrandBanner(height: 112, borderRadius: 24),
                const SizedBox(height: 20),
              ],
              Text(
                _isLogin
                    ? 'Your next journey starts here'
                    : 'Make room for more journeys',
                style: AppTheme.playfair(28, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin
                    ? 'Sign in to book, track trips and keep every detail together.'
                    : 'One account for bookings, updates and invoices.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              // Authentication tabs matching Figma 03 · Sign in (#F0E8D8 pill)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.borderCream,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    _buildAuthTab('Log in', _isLogin, () {
                      setState(() => _isLogin = true);
                    }),
                    const SizedBox(width: 6),
                    _buildAuthTab('Create account', !_isLogin, () {
                      setState(() => _isLogin = false);
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Continue with Google button
              RhinoSecondaryButton(
                label: 'Continue with Google',
                leading: const GoogleLogoMark(size: 20),
                onPressed: _handleGoogleTap,
              ),
              const SizedBox(height: 16),

              Center(
                child: Text(
                  _isLogin
                      ? 'or use your email'
                      : 'or create an account with email',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
              ),
              const SizedBox(height: 16),

              if (!_isLogin) ...[
                RhinoLabeledField(
                  label: 'Full name',
                  controller: _nameController,
                  hint: 'Your full name',
                ),
                const SizedBox(height: 14),
              ],

              RhinoLabeledField(
                label: _isLogin ? 'Email address' : 'Email address · Required',
                controller: _emailController,
                hint: 'you@gmail.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              RhinoLabeledField(
                label: 'Password',
                controller: _passwordController,
                hint: _isLogin
                    ? 'Enter your password'
                    : 'Create a secure password',
                obscureText: _obscurePassword,
                suffix: TextButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  child: Text(
                    _obscurePassword ? 'Show' : 'Hide',
                    style: AppTheme.nunito(
                      13,
                      weight: FontWeight.w600,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ),

              if (!_isLogin) ...[
                const SizedBox(height: 14),
                RhinoLabeledField(
                  label: 'Contact phone',
                  controller: _phoneController,
                  hint: '+91  Your phone number',
                  keyboardType: TextInputType.phone,
                  helperText: 'For your driver and trip coordination only.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  children: [
                    Text(
                      'By creating an account, you agree to our ',
                      style: AppTheme.nunito(12, color: AppTheme.textMuted),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TermsScreen()),
                      ),
                      child: Text(
                        'Terms',
                        style: AppTheme.nunito(
                          12,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    Text(
                      ' & ',
                      style: AppTheme.nunito(12, color: AppTheme.textMuted),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                      ),
                      child: Text(
                        'Privacy Policy.',
                        style: AppTheme.nunito(
                          12,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordScreen(),
                      ),
                    ),
                    child: Text(
                      'Forgot password?',
                      style: AppTheme.nunito(
                        13,
                        weight: FontWeight.w600,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                ),
              ],

              if (_showPartnerRolePicker) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.forestTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _roleChip('Traveler', 'user'),
                      const SizedBox(width: 6),
                      _roleChip('Driver', 'driver'),
                      const SizedBox(width: 6),
                      _roleChip('Admin', 'admin'),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              RhinoPrimaryButton(
                label: _isLogin ? 'Log in with email' : 'Create account',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              RhinoSecondaryButton(
                label: 'Explore as a guest',
                onPressed: _exploreAsGuest,
              ),
              const SizedBox(height: 14),
              Text(
                'Guests can browse freely. Sign in before sending a booking request; your trip draft stays saved.',
                style: AppTheme.nunito(12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _showPartnerRolePicker = !_showPartnerRolePicker;
                      if (!_showPartnerRolePicker) _selectedRole = 'user';
                    });
                  },
                  child: Text(
                    _showPartnerRolePicker
                        ? 'Hide partner & admin portal switch'
                        : 'Driver or Admin portal sign-in',
                    style: AppTheme.nunito(
                      12,
                      weight: FontWeight.w600,
                      color: AppTheme.primaryGreen,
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

  Widget _buildAuthTab(String title, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: AppTheme.nunito(
              14,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTheme.primaryGreen : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleChip(String label, String role) {
    final active = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppTheme.primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTheme.nunito(
              12,
              weight: FontWeight.w700,
              color: active ? Colors.white : AppTheme.primaryGreen,
            ),
          ),
        ),
      ),
    );
  }
}
