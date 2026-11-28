import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'server_selection_screen.dart';
import 'speed_test_screen.dart';
import 'settings_screen.dart';

class ConnectionDetailsScreen extends StatelessWidget {
  final String currentCountry;
  final String currentCity;
  final String currentPing;
  final bool isConnected;

  const ConnectionDetailsScreen({
    super.key,
    this.currentCountry = 'Canada',
    this.currentCity = 'Toronto',
    this.currentPing = '24',
    this.isConnected = false,
  });

  @override
  Widget build(BuildContext context) {
    final String flag =
    currentCountry == 'Canada' ? '🇨🇦' : '🇺🇸';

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
                      '$flag $currentCity, $currentCountry',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'Server Name',
                      'SafeConnect $currentCountry',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'VPN Protocol',
                      'WireGuard',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'Server Ping',
                      '$currentPing ms',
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
                      '--',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'VPN IP Address',
                      '--',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'Data Downloaded',
                      '--',
                    ),

                    const Divider(height: 25),

                    buildDetailRow(
                      'Data Uploaded',
                      '--',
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ServerSelectionScreen(
                      currentCountry: currentCountry,
                    ),
              ),
            );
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
                builder: (settingsContext) =>
                    SettingsScreen(
                      onServersTap: () {
                        Navigator.push(
                          settingsContext,
                          MaterialPageRoute(
                            builder: (context) =>
                                ServerSelectionScreen(
                                  currentCountry: currentCountry,
                                ),
                          ),
                        );
                      },
                    ),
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