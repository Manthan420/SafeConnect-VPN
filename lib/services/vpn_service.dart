import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:wireguard_flutter/wireguard_flutter.dart';

const _defaultApiBase = 'http://20.104.103.148:3000';
const _defaultWgEndpoint = '20.104.103.148:51820';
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
  String _apiBase = _defaultApiBase;
  String _wgEndpoint = _defaultWgEndpoint;

  String get currentApiBase => _apiBase;
  String get currentWgEndpoint => _wgEndpoint;

  void setServer({String? apiUrl, String? endpoint}) {
    _apiBase = (apiUrl != null && apiUrl.isNotEmpty) ? apiUrl : _defaultApiBase;
    _wgEndpoint =
        (endpoint != null && endpoint.isNotEmpty) ? endpoint : _defaultWgEndpoint;
  }

  String get _tokenKey =>
      _apiBase == _defaultApiBase ? 'token' : 'token_${Uri.encodeComponent(_apiBase)}';

  String get _usernameKey => _apiBase == _defaultApiBase
      ? 'username'
      : 'username_${Uri.encodeComponent(_apiBase)}';

  // One native subscription shared by all screens: a second EventChannel listen would replace the first.
  late final ValueNotifier<VpnStage> stage = _watchStage();
  DateTime? connectedSince;
  String? tunnelIp;

  ValueNotifier<VpnStage> _watchStage() {
    final notifier = ValueNotifier(VpnStage.disconnected);
    _wg.vpnStageSnapshot.listen((s) {
      if (s == VpnStage.connected) connectedSince ??= DateTime.now();
      if (s == VpnStage.disconnected) connectedSince = null;
      notifier.value = s;
    });
    return notifier;
  }

  /// First address on the `Address =` line of a WireGuard config, without the mask.
  static String? addressFromConfig(String config) => RegExp(
        r'^\s*Address\s*=\s*([^\s,/]+)',
        multiLine: true,
      ).firstMatch(config)?.group(1);

  Future<bool> get hasSession async =>
      await _storage.read(key: _tokenKey) != null;

  Future<String?> get username => _storage.read(key: _usernameKey);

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
    await _storage.write(key: _tokenKey, value: data['token'] as String);
    await _storage.write(key: _usernameKey, value: name);
  }

  Future<void> logout() async {
    try {
      await disconnect();
    } catch (_) {
      // Always clear local session even if the tunnel is already down.
    } finally {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _usernameKey);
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
    final token = await _storage.read(key: _tokenKey);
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
        await _storage.delete(key: _tokenKey);
        await _storage.delete(key: _usernameKey);
      }
      rethrow;
    }

    final config = (data['config'] as String).replaceFirst(
      '[Interface]',
      '[Interface]\nPrivateKey = $privateKey',
    );

    tunnelIp = addressFromConfig(config);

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
