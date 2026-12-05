import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
import '../services/vpn_service.dart';
import '../theme/app_theme.dart';
import 'speed_test_screen.dart';
import 'settings_screen.dart';

class ConnectionDetailsScreen extends StatefulWidget {
  final String currentCountry;
  final String currentCity;
  final String currentFlag;
  final VoidCallback onServersTap;

  const ConnectionDetailsScreen({
    super.key,
    required this.currentCountry,
    required this.currentCity,
    required this.currentFlag,
    required this.onServersTap,
  });

  @override
  State<ConnectionDetailsScreen> createState() =>
      _ConnectionDetailsScreenState();
}

class _ConnectionDetailsScreenState extends State<ConnectionDetailsScreen> {
  final _vpn = VpnService.instance;
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    // Refreshes both the status and the running duration.
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _duration(DateTime since) {
    final d = DateTime.now().difference(since);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = _vpn.stage.value == VpnStage.connected;
    final since = _vpn.connectedSince;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connection Details'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Connection Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Column(
                  children: [
                    Icon(
                      Icons.shield,
                      size: 45,
                      color: isConnected
                          ? AppTheme.accent
                          : AppTheme.textSecondary,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      isConnected
                          ? 'Connected'
                          : 'Not Connected',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      isConnected
                          ? 'Your connection is protected'
                          : 'No active VPN connection',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Server Information
              sectionTitle('SERVER INFORMATION'),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(14),
                ),

                child: Column(
                  children: [

                    buildDetailRow(
                      'Location',
                      '${widget.currentFlag} ${widget.currentCity}, ${widget.currentCountry}',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'Server Name',
                      'SafeConnect ${widget.currentCountry}',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'VPN Protocol',
                      'WireGuard',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Session Information
              sectionTitle('SESSION INFORMATION'),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(14),
                ),

                child: Column(
                  children: [

                    buildDetailRow(
                      'Connection Duration',
                      isConnected && since != null ? _duration(since) : '--',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'VPN IP Address',
                      isConnected ? _vpn.tunnelIp ?? '--' : '--',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppTheme.card,
        currentIndex: 0,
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
                builder: (context) =>
                const SpeedTestScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SettingsScreen(onServersTap: widget.onServersTap),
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

  // Section Heading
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


  Widget buildDetailRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ),

        const SizedBox(width: 10),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
