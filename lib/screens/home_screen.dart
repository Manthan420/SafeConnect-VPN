import 'dart:async';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
import '../services/vpn_service.dart';
import 'auth_screen.dart';
import 'server_selection_screen.dart';
import 'settings_screen.dart';
import 'speed_test_screen.dart';
import 'connection_details_screen.dart';
import 'devices_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final _vpn = VpnService.instance;
  StreamSubscription<VpnStage>? _stageSub;
  VpnStage stage = VpnStage.disconnected;
  bool _isLoggedIn = false;
  String? _username;

  bool get isConnected => stage == VpnStage.connected;
  bool get isBusy =>
      stage == VpnStage.connecting ||
      stage == VpnStage.preparing ||
      stage == VpnStage.disconnecting;

  @override
  void initState() {
    super.initState();
    _refreshSession();
    _stageSub = _vpn.stages.listen((s) {
      if (mounted) setState(() => stage = s);
    });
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

  Future<bool> _openAuth() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
    await _refreshSession();
    return result == true;
  }

  Future<void> _logout() async {
    await _vpn.logout();
    await _refreshSession();
    if (mounted) {
      showError('Signed out');
    }
  }

  @override
  void dispose() {
    _stageSub?.cancel();
    super.dispose();
  }

  Future<void> toggleConnection() async {
    try {
      if (isConnected) {
        await _vpn.disconnect();
      } else {
        await _vpn.connect();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.unauthorized) {
        final signedIn = await _openAuth();
        if (signedIn && mounted) {
          await toggleConnection();
        }
        return;
      }
      showError(e.message);
    } catch (_) {
      showError('Could not connect. Check your network and try again.');
    }
  }

  void showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String selectedCountry = 'Canada';
  String selectedCity = 'Toronto (vpn1)';
  String selectedPing = '24';
  String selectedFlag = '🇨🇦';

  Future<void> openServerSelection() async {
    final selectedServer = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => ServerSelectionScreen(
          currentCountry: selectedCountry,
          currentCity: selectedCity,
        ),
      ),
    );

    if (selectedServer != null) {
      final newEndpoint = selectedServer['endpoint'] ?? '';
      final changed = selectedServer['city'] != selectedCity ||
          (newEndpoint.isNotEmpty && newEndpoint != _vpn.currentWgEndpoint);
      if (changed && isConnected) {
        await _vpn.disconnect();
      }
      _vpn.setServer(
        apiUrl: selectedServer['apiUrl'],
        endpoint: selectedServer['endpoint'],
      );
      if (mounted) {
        setState(() {
          selectedCountry = selectedServer['country']!;
          selectedCity = selectedServer['city']!;
          selectedPing = selectedServer['ping']!;
          selectedFlag = selectedServer['flag']!;
        });
      }
      await _refreshSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
              Icons.shield_outlined,
              color: AppTheme.accent,
            ),
            const SizedBox(width: 10),
            const Text('SafeConnect VPN'),
          ],
        ),
        actions: [
          if (_isLoggedIn)
            TextButton.icon(
              onPressed: _logout,
              icon: const Icon(
                Icons.logout,
                size: 18,
                color: AppTheme.disconnected,
              ),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: AppTheme.disconnected),
              ),
            )
          else
            TextButton.icon(
              onPressed: _openAuth,
              icon: const Icon(Icons.login, size: 18, color: AppTheme.accent),
              label: const Text(
                'Sign In',
                style: TextStyle(color: AppTheme.accent),
              ),
            ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppTheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.shield_outlined,
                    color: Colors.white,
                    size: 35,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'SafeConnect VPN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Secure your connection',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Connection Details'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConnectionDetailsScreen(
                      currentCountry: selectedCountry,
                      currentCity: selectedCity,
                      currentPing: selectedPing,
                      isConnected: isConnected,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.devices_outlined),
              title: const Text('Devices & History'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DevicesHistoryScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(_isLoggedIn ? Icons.logout : Icons.login),
              title: Text(_isLoggedIn ? 'Sign Out' : 'Sign In / Register'),
              subtitle: _isLoggedIn && _username != null && _username!.isNotEmpty
                  ? Text(
                      'Signed in as $_username',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  : null,
              onTap: () {
                Navigator.pop(context);
                if (_isLoggedIn) {
                  _logout();
                } else {
                  _openAuth();
                }
              },
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Connection status
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: isConnected
                        ? AppTheme.connected
                        : AppTheme.disconnected,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isConnected
                        ? 'Connected'
                        : isBusy
                            ? 'Connecting...'
                            : 'Not Connected',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                isConnected
                    ? 'Your connection is protected'
                    : 'Tap below to secure your connection',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                ),
              ),

              const SizedBox(height: 30),

              // Connect button
              Center(
                child: SizedBox(
                  width: 180,
                  height: 180,
                  child: ElevatedButton(
                    onPressed: isBusy ? null : toggleConnection,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConnected
                          ? AppTheme.disconnected
                          : AppTheme.primary,
                      shape: const CircleBorder(),
                      minimumSize: const Size(180, 180),
                      padding: EdgeInsets.zero,
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isConnected
                              ? Icons.power_settings_new
                              : Icons.power_settings_new,
                          size: 48,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isConnected ? 'Disconnect' : 'Connect',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // Selected server card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: InkWell(
                  onTap: () {
                    openServerSelection();
                  },

                  child: Row(
                    children: [
                      Text(
                      selectedFlag,
                      style: const TextStyle(fontSize: 32),
                    ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SELECTED SERVER',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              selectedCountry,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$selectedCity · $selectedPing ms',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Connection information
              Row(
                children: [
                  Expanded(
                    child: buildInfoCard(
                      'Download',
                      '0.0',
                      'Mbps',
                      Icons.download,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: buildInfoCard(
                      'Upload',
                      '0.0',
                      'Mbps',
                      Icons.upload,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: buildInfoCard(
                      'Ping',
                      '--',
                      'ms',
                      Icons.network_check,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'Private browsing starts with a tap.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppTheme.card,
        currentIndex: 0,
        selectedItemColor: AppTheme.accent,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == 1) {
            openServerSelection();
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SettingsScreen(
                  onServersTap: () {
                    Navigator.pop(context);
                    openServerSelection();
                  },
                ),
              ),
            );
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

  // Reusable information card
  Widget buildInfoCard(
      String title,
      String value,
      String unit,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppTheme.accent,
          ),

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            unit,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
