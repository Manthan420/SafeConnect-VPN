import 'package:flutter/material.dart';
import '../services/vpn_service.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';
import 'speed_test_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onServersTap;

  const SettingsScreen({
    super.key,
    required this.onServersTap,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _vpn = VpnService.instance;
  String selectedProtocol = 'WireGuard';
  String selectedLanguage = 'English';

  bool autoConnect = false;
  bool killSwitch = false;
  bool _isLoggedIn = false;
  String? _username;

  @override
  void initState() {
    super.initState();
    _refreshSession();
  }

  Future<void> _refreshSession() async {
    final loggedIn = await _vpn.hasSession;
    final username = loggedIn ? await _vpn.username : null;
    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
        _username = username;
      });
    }
  }

  Future<void> _handleAuthTap() async {
    if (_isLoggedIn) {
      await _vpn.logout();
      await _refreshSession();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed out')),
        );
      }
    } else {
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
      await _refreshSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Manage SafeConnect for you.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

          sectionTitle('ACCOUNT'),

          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: Icon(
                _isLoggedIn ? Icons.logout : Icons.login,
                color: _isLoggedIn ? AppTheme.disconnected : AppTheme.accent,
              ),
              title: Text(
                _isLoggedIn ? 'Sign Out' : 'Sign In / Register',
                style: TextStyle(
                  color: _isLoggedIn
                      ? AppTheme.disconnected
                      : AppTheme.textPrimary,
                ),
              ),
              subtitle: _isLoggedIn && _username != null && _username!.isNotEmpty
                  ? Text(
                      'Signed in as $_username',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  : null,
              trailing: const Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
              ),
              onTap: _handleAuthTap,
            ),
          ),

          const SizedBox(height: 25),

          sectionTitle('CONNECTION'),

          const SizedBox(height: 12),

          // VPN Protocol
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: AppTheme.accent,
                ),

                const SizedBox(width: 15),

                const Expanded(
                  child: Text(
                    'VPN Protocol',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),

                DropdownButton<String>(
                  value: selectedProtocol,
                  dropdownColor: AppTheme.card,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: 'WireGuard',
                      child: Text('WireGuard'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedProtocol = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Auto Connect
          Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SwitchListTile(
              secondary: const Icon(
                Icons.power_settings_new,
                color: AppTheme.accent,
              ),
              title: const Text('Auto Connect'),
              subtitle: const Text(
                'Connect when the app opens',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              value: autoConnect,
              activeThumbColor: AppTheme.primary,
              onChanged: (value) {
                setState(() {
                  autoConnect = value;
                });
              },
            ),
          ),

          const SizedBox(height: 12),


          const SizedBox(height: 25),

          sectionTitle('APP PREFERENCES'),

          const SizedBox(height: 12),

          // Language
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.language,
                  color: AppTheme.accent,
                ),

                const SizedBox(width: 15),

                const Expanded(
                  child: Text('Language'),
                ),

                DropdownButton<String>(
                  value: selectedLanguage,
                  dropdownColor: AppTheme.card,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: 'English',
                      child: Text('English'),
                    ),
                    DropdownMenuItem(
                      value: 'French',
                      child: Text('French'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedLanguage = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // About application
          Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.info_outline,
                color: AppTheme.accent,
              ),
              title: const Text('About SafeConnect'),
              subtitle: const Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
              ),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: AppTheme.card,
                      title: const Text('About SafeConnect'),
                      content: const Text(
                        'SafeConnect VPN is a simple mobile application '
                            'designed to provide secure internet connections.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Close',
                            style: TextStyle(
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppTheme.card,
        currentIndex: 3,
        selectedItemColor: AppTheme.accent,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(
              context,
                  (route) => route.isFirst,
            );
          } else if (index == 1) {
            widget.onServersTap();
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SpeedTestScreen(),
              ),
            );
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dns_outlined),
            label: 'Servers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.speed),
            label: 'Speed Test',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // Reusable section heading
  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.accent,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}