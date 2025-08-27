import 'package:flutter/material.dart';
import '../widgets/glass_morphism.dart';
import '../services/database_service.dart';
import 'auth/login_screen.dart' as auth;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _autoSaveHistory = true;
  bool _hapticFeedback = true;
  String _selectedTheme = 'Auto';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Profile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GlassCard(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.settings, color: Colors.white, size: 20),
                    onTap: () => _showSettingsDialog(),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Profile Info Section
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Avatar
                    GlassMorphism(
                      borderRadius: 50,
                      padding: const EdgeInsets.all(20),
                      opacity: 0.3,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      ),
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Scanner User',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'scanner@example.com',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem('142', 'Scans'),
                        _buildDivider(),
                        _buildStatItem('28', 'This Month'),
                        _buildDivider(),
                        _buildStatItem('5', 'Types'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Settings Section
              _buildSettingsSection(),

              const SizedBox(height: 24),

              // Actions Section
              _buildActionsSection(),

              // Bottom spacing for navigation
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildSettingsSection() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preferences',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _buildSettingsItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Get notified about scan results',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
              activeColor: Colors.white,
              activeTrackColor: Colors.blue.withOpacity(0.5),
            ),
          ),

          _buildSettingsItem(
            icon: Icons.history,
            title: 'Auto-save History',
            subtitle: 'Automatically save scan history',
            trailing: Switch(
              value: _autoSaveHistory,
              onChanged: (value) {
                setState(() {
                  _autoSaveHistory = value;
                });
              },
              activeColor: Colors.white,
              activeTrackColor: Colors.blue.withOpacity(0.5),
            ),
          ),

          _buildSettingsItem(
            icon: Icons.vibration,
            title: 'Haptic Feedback',
            subtitle: 'Vibrate on successful scan',
            trailing: Switch(
              value: _hapticFeedback,
              onChanged: (value) {
                setState(() {
                  _hapticFeedback = value;
                });
              },
              activeColor: Colors.white,
              activeTrackColor: Colors.blue.withOpacity(0.5),
            ),
          ),

          _buildSettingsItem(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: _selectedTheme,
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.7),
              size: 16,
            ),
            onTap: () => _showThemeSelector(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection() {
    return Column(
      children: [
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildActionItem(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'Get help and contact support',
                onTap: () => _showHelpDialog(),
              ),
              const Divider(color: Colors.white24),
              _buildActionItem(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'App version and information',
                onTap: () => _showAboutDialog(),
              ),
              const Divider(color: Colors.white24),
              _buildActionItem(
                icon: Icons.star_outline,
                title: 'Rate App',
                subtitle: 'Rate us on the app store',
                onTap: () => _rateApp(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Logout button
        GlassButton(
          text: 'Sign Out',
          onPressed: () => _showSignOutDialog(),
          icon: Icons.logout,
          color: Colors.red.withOpacity(0.3),
          width: double.infinity,
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.7),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          blur: 20,
          opacity: 0.2,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.settings, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'Advanced Settings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close, color: Colors.white, size: 24),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Advanced settings will be available in future updates.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GlassButton(
                text: 'OK',
                onPressed: () => Navigator.of(context).pop(),
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showThemeSelector() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          blur: 20,
          opacity: 0.2,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Theme',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ...['Auto', 'Light', 'Dark'].map(
                (theme) => RadioListTile<String>(
                  title: Text(theme, style: TextStyle(color: Colors.white)),
                  value: theme,
                  groupValue: _selectedTheme,
                  onChanged: (value) {
                    setState(() {
                      _selectedTheme = value!;
                    });
                    Navigator.of(context).pop();
                  },
                  activeColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpDialog() {
    // Help dialog implementation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Help & Support coming soon!'),
        backgroundColor: Colors.white.withOpacity(0.2),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          blur: 20,
          opacity: 0.2,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code_scanner, color: Colors.white, size: 48),
              const SizedBox(height: 16),
              Text(
                'QR Access Scanner',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'A powerful QR code scanner with glass morphism design.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GlassButton(
                text: 'OK',
                onPressed: () => Navigator.of(context).pop(),
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _rateApp() {
    // Rate app functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Thank you for your interest in rating our app!'),
        backgroundColor: Colors.white.withOpacity(0.2),
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          blur: 20,
          opacity: 0.2,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Sign Out',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to sign out?',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassButton(
                      text: 'Sign Out',
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await _signOut();
                      },
                      color: Colors.red.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await DatabaseService.setCurrentUserId(null);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const auth.LoginScreen()),
      (route) => false,
    );
  }
}
