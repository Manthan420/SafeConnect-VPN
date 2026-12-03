
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  final List<Map<String, String>> faqs = const [
    {
      'question': 'What is a VPN?',
      'answer':
      'A VPN (Virtual Private Network) creates a secure connection '
          'between your device and the internet. It helps protect your '
          'internet traffic and privacy.',
    },
    {
      'question': 'How do I connect to a VPN server?',
      'answer':
      'Open the Home screen and tap the Connect button. '
          'SafeConnect will attempt to establish a secure connection '
          'using the selected server.',
    },
    {
      'question': 'How do I change my server?',
      'answer':
      'Open the Servers screen, choose an available server, '
          'and select it. You can then connect using that server.',
    },
    {
      'question': 'Why is my VPN connection slow?',
      'answer':
      'Connection speed can depend on your internet connection, '
          'server distance, and server load. Try selecting another '
          'server to see whether performance improves.',
    },
    {
      'question': 'Is my internet traffic protected?',
      'answer':
      'When the VPN connection is successfully established, '
          'your internet traffic is routed through the VPN tunnel. '
          'Protection also depends on your device and network settings.',
    },
    {
      'question': 'How do I disconnect?',
      'answer':
      'Return to the Home screen and tap the Disconnect button '
          'to end your VPN connection.',
    },
    {
      'question': 'Can I use SafeConnect without signing in?',
      'answer':
      'Some features may require an account. Sign in or register '
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frequently Asked Questions'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'How can we help?',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find answers to common questions about SafeConnect VPN.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),

          ...faqs.map(
                (faq) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  iconColor: AppTheme.accent,
                  collapsedIconColor: AppTheme.textSecondary,
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    16, 0, 16, 16,
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        faq['answer']!,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          height: 1.5,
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
