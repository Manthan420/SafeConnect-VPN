import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/main.dart';
import 'package:vpn/screens/speed_test_screen.dart';

void main() {
  group('SafeConnectApp widget tests', () {
    testWidgets('renders HomeScreen with initial disconnected state and server', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const SafeConnectApp());
      await tester.pump();

      expect(find.text('SafeConnect VPN'), findsOneWidget);
      expect(find.text('Not Connected'), findsOneWidget);
      expect(find.text('Connect'), findsOneWidget);
      expect(find.text('Canada'), findsOneWidget);
      expect(find.text('Toronto (vpn1) · 24 ms'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('SpeedTestScreen renders initial idle state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: SpeedTestScreen()));
      await tester.pump();

      expect(find.widgetWithText(AppBar, 'Speed Test'), findsOneWidget);
      expect(find.text('Start Test'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Upload'), findsOneWidget);
      expect(find.text('Ping'), findsOneWidget);
    });
  });
}
