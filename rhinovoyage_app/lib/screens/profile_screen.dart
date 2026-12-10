import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'driver_dashboard_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'support_screen.dart';
import 'legal_hub_screen.dart';
import 'main_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.cream,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen)),
      );
    }

    final isLoggedIn = _user != null;
    final fullName = isLoggedIn ? (_user!['name'] ?? 'Traveler').toString() : 'Guest Traveler';
    final firstName = fullName.split(' ').first;
    final email = isLoggedIn ? (_user!['email'] ?? '').toString() : 'Sign in for synced trips & receipts';
    final phone = isLoggedIn ? (_user!['phone'] ?? '').toString() : '';
    final role = isLoggedIn ? (_user!['role'] ?? 'user').toString() : 'guest';

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RhinoBreadcrumbBack(label: 'Your Account'),
              const SizedBox(height: 10),
              Text(
                'Hello, $firstName',
                style: AppTheme.playfair(30, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Your Northeast story starts here.',
                style: AppTheme.nunito(14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 18),

              // Green Summary Card (#ECF3ED) matching Figma 29 · Profile
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.forestTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      style: AppTheme.playfair(24, color: AppTheme.primaryGreen),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(phone, style: AppTheme.nunito(14, color: AppTheme.textPrimary)),
                    ],
                    const SizedBox(height: 4),
                    Text(email, style: AppTheme.nunito(14, color: AppTheme.textPrimary)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        if (!isLoggedIn) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          ).then((_) => _loadUser());
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          ).then((_) => _loadUser());
                        }
                      },
                      child: Text(
                        isLoggedIn ? 'Edit profile →' : 'Sign in or create account →',
                        style: AppTheme.nunito(
                          13,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (role == 'admin')
                _menuTile(
                  'Admin Command Portal',
                  'Manage dispatch, fleet availability & pricing',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                  ),
                ),
              if (role == 'driver')
                _menuTile(
                  'Driver Partner Dashboard',
                  'Assigned trips, verification & payouts',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DriverDashboardScreen()),
                  ),
                ),

              _menuTile(
                'My trips',
                'Requests, upcoming journeys and memories',
                () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainNavigation(initialIndex: 4)),
                  (route) => false,
                ),
              ),
              _menuTile(
                'Notifications',
                'Booking updates, driver dispatch and invoices',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                ),
              ),
              _menuTile(
                'Help & support',
                'Contact our local Sivasagar team',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SupportScreen()),
                ),
              ),
              _menuTile(
                'Legal & policies',
                'Cancellation, refunds, GST & privacy terms',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LegalHubScreen()),
                ),
              ),

              const SizedBox(height: 14),
              if (isLoggedIn)
                RhinoSecondaryButton(
                  label: 'Log out',
                  borderColor: AppTheme.errorBg,
                  textColor: AppTheme.errorText,
                  onPressed: _logout,
                )
              else
                RhinoPrimaryButton(
                  label: 'Log in / Register',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ).then((_) => _loadUser()),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuTile(String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.borderCream),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AppTheme.primaryGreen,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTheme.nunito(13, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
