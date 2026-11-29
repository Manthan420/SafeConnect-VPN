import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('exposes expected SafeConnect brand colors', () {
      expect(AppTheme.background, const Color(0xFF12121A));
      expect(AppTheme.card, const Color(0xFF20202B));
      expect(AppTheme.primary, const Color(0xFF7545E8));
      expect(AppTheme.accent, const Color(0xFFA78BFA));
      expect(AppTheme.textPrimary, const Color(0xFFFFFFFF));
      expect(AppTheme.textSecondary, const Color(0xFFA3A3B2));
      expect(AppTheme.connected, const Color(0xFF22C55E));
      expect(AppTheme.disconnected, const Color(0xFFEF4444));
    });

    test('darkTheme configures Material 3 dark palette and button style', () {
      final theme = AppTheme.darkTheme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppTheme.background);
      expect(theme.colorScheme.primary, AppTheme.primary);
      expect(theme.colorScheme.secondary, AppTheme.accent);
      expect(theme.colorScheme.surface, AppTheme.card);
      expect(theme.colorScheme.error, AppTheme.disconnected);
      expect(theme.appBarTheme.backgroundColor, AppTheme.background);
      expect(theme.appBarTheme.foregroundColor, AppTheme.textPrimary);
      expect(theme.elevatedButtonTheme.style, isNotNull);
    });
  });
}
