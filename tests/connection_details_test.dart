import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/screens/connection_details_screen.dart';
import 'package:vpn/services/vpn_service.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';

void main() {
  test('addressFromConfig reads the tunnel IP without the mask', () {
    expect(
      VpnService.addressFromConfig('[Interface]\nAddress = 10.8.0.2/32, fd00::2/128\n'),
      '10.8.0.2',
    );
    expect(VpnService.addressFromConfig('[Interface]\n'), isNull);
  });

  testWidgets('details follow the VPN stage while open', (tester) async {
    final vpn = VpnService.instance;
    await tester.pumpWidget(MaterialApp(
      home: ConnectionDetailsScreen(
        currentCountry: 'Canada',
        currentCity: 'Toronto (vpn1)',
        currentFlag: '🇨🇦',
        onServersTap: () {},
      ),
    ));
    expect(find.text('Not Connected'), findsOneWidget);

    vpn.tunnelIp = '10.8.0.2';
    vpn.connectedSince = DateTime.now().subtract(const Duration(minutes: 2));
    vpn.stage.value = VpnStage.connected;
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('10.8.0.2'), findsOneWidget);
    expect(find.textContaining('00:02:'), findsOneWidget);

    vpn.stage.value = VpnStage.disconnected;
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Not Connected'), findsOneWidget);
    expect(find.text('10.8.0.2'), findsNothing);
  });
}
