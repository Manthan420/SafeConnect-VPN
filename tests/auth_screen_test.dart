import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/screens/auth_screen.dart';
import 'package:vpn/services/vpn_service.dart';
import 'package:vpn/theme/app_theme.dart';

void main() {
  testWidgets('AuthScreen toggles between Sign In and Register modes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const AuthScreen(),
      ),
    );

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Invite Code'), findsNothing);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Invite Code'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Create Account'), findsOneWidget);
  });

  testWidgets('AuthScreen submits login and shows ApiException errors', (
    WidgetTester tester,
  ) async {
    String? submittedName;
    String? submittedPassword;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: AuthScreen(
          onLogin: (name, password) async {
            submittedName = name;
            submittedPassword = password;
            throw ApiException('Invalid credentials', 401);
          },
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'alice',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(submittedName, 'alice');
    expect(submittedPassword, 'secret');
    expect(find.text('Invalid credentials'), findsOneWidget);
  });

  testWidgets('AuthScreen registers then logs in and pops true', (
    WidgetTester tester,
  ) async {
    final calls = <String>[];
    bool? popResult;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              popResult = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => AuthScreen(
                    onRegister: (name, password, code) async {
                      calls.add('register:$name:$code');
                    },
                    onLogin: (name, password) async {
                      calls.add('login:$name');
                    },
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'bob',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'pass123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Invite Code'),
      'INVITE42',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(calls, ['register:bob:INVITE42', 'login:bob']);
    expect(popResult, isTrue);
  });
}
