import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:wireguard_flutter/wireguard_flutter.dart';

// ill push theme on live env ! i know ! but its just a test , and ill change those stuff , for future
const _apiBase = 'http://20.104.103.148:3000';
const _wgEndpoint = '20.104.103.148:51820';
const _tunnelName = 'wg0';

class ApiException implements Exception {
  ApiException(this.message, this.status);
  final String message;
  final int status;

  bool get unauthorized => status == 401;

  @override
  String toString() => message;
}

/// Talks to the backend API and drives the WireGuard tunnel.
class VpnService {
  VpnService._();
  static final instance = VpnService._();

  static const _storage = FlutterSecureStorage();
  final _wg = WireGuardFlutter.instance;
  bool _initialized = false;

  Stream<VpnStage> get stages => _wg.vpnStageSnapshot;

  Future<bool> get hasSession async =>
      await _storage.read(key: 'token') != null;

  Future<String?> get username => _storage.read(key: 'username');

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body, {
    String? token,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_apiBase$path'),
          headers: {
            'content-type': 'application/json',
            if (token != null) 'authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 400)
      throw ApiException(
        data['error'] as String? ?? 'Request failed',
        res.statusCode,
      );
    return data;
  }

  Future<void> register(String name, String password, String code) =>
      _post('/register', {'name': name, 'password': password, 'code': code});

  Future<void> login(String name, String password) async {
    final data = await _post('/login', {'name': name, 'password': password});
    if (data['role'] != 'user') {
      throw ApiException(
        'This account is read-only, use the web dashboard.',
        403,
      );
    }
    await _storage.write(key: 'token', value: data['token'] as String);
    await _storage.write(key: 'username', value: name);
  }

  Future<void> logout() async {
    try {
      await disconnect();
    } catch (_) {
      // Always clear local session even if the tunnel is already down.
    } finally {
      await _storage.delete(key: 'token');
      await _storage.delete(key: 'username');
    }
  }

  /// The private key never leaves the device; only the public key is sent to the API.
  Future<String> _publicKey() async {
    // Generated once, then reused so the server hands back the same IP.
    if (await _storage.read(key: 'wg_private') == null) {
      final keyPair = await X25519().newKeyPair();
      await _storage.write(
        key: 'wg_private',
        value: base64.encode(await keyPair.extractPrivateKeyBytes()),
      );
      await _storage.write(
        key: 'wg_public',
        value: base64.encode((await keyPair.extractPublicKey()).bytes),
      );
    }
    return (await _storage.read(key: 'wg_public'))!;
  }

  Future<void> connect() async {
    final token = await _storage.read(key: 'token');
    if (token == null) throw ApiException('Not logged in', 401);

    final publicKey = await _publicKey();
    final privateKey = await _storage.read(key: 'wg_private');
    final Map<String, dynamic> data;
    try {
      data = await _post('/connect', {
        'publicKey': publicKey,
      }, token: token);
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _storage.delete(key: 'token');
        await _storage.delete(key: 'username');
      }
      rethrow;
    }

    final config = (data['config'] as String).replaceFirst(
      '[Interface]',
      '[Interface]\nPrivateKey = $privateKey',
    );

    if (!_initialized) {
      await _wg.initialize(interfaceName: _tunnelName);
      _initialized = true;
    }
    await _wg.startVpn(
      serverAddress: _wgEndpoint,
      wgQuickConfig: config,
      providerBundleIdentifier:
          'com.example.vpn', // this is only for ios thing !
      // more proof check it out : https://pub.dev/packages/wireguard_flutter_plus part 3 its talking about ios part
    );
  }

  Future<void> disconnect() async {
    if (_initialized) await _wg.stopVpn();
  }
}
