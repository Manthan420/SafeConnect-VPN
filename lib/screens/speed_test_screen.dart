import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'server_selection_screen.dart';
import 'settings_screen.dart';

class SpeedTestScreen extends StatefulWidget {
  const SpeedTestScreen({super.key});

  @override
  State<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

class _SpeedTestScreenState extends State<SpeedTestScreen> {

  String downloadSpeed = '--';
  String uploadSpeed = '--';
  String ping = '--';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speed Test'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const Text(
                'Check your connection speed',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 35),

              // Speed indicator
              Container(
                width: 190,
                height: 190,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primary,
                    width: 5,
                  ),
                  color: AppTheme.card,
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const Icon(
                      Icons.speed,
                      color: AppTheme.accent,
                      size: 35,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      downloadSpeed,
                      style: const TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      'Mbps',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // Download, Upload and Ping
              Row(
                children: [
                  Expanded(
                    child: buildSpeedCard(
                      'Download',
                      downloadSpeed,
                      'Mbps',
                      Icons.download,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: buildSpeedCard(
                      'Upload',
                      uploadSpeed,
                      'Mbps',
                      Icons.upload,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: buildSpeedCard(
                      'Ping',
                      ping,
                      'ms',
                      Icons.network_check,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),

              // Start Test Button
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: () {},

                  child: const Text(
                    'Start Test',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppTheme.card,
        currentIndex: 2,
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
                builder: (context) => const ServerSelectionScreen(
                  currentCountry: 'Canada',
                ),
              ),
            );
          } else if (index == 2) {
            // Already on Speed Test screen
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (settingsContext) => SettingsScreen(
                  onServersTap: () {
                    Navigator.push(
                      settingsContext,
                      MaterialPageRoute(
                        builder: (context) =>
                        const ServerSelectionScreen(
                          currentCountry: 'Canada',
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

  // Reusable speed information card
  Widget buildSpeedCard(
      String title,
      String value,
      String unit,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        children: [

          Icon(
            icon,
            color: AppTheme.accent,
            size: 20,
          ),

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            unit,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}