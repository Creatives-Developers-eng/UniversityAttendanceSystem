import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

/// Result of a backend discovery attempt
class DiscoveryResult {
  final bool isFound;
  final String? url;
  final String? ip;
  final int? port;
  final String? message;

  const DiscoveryResult({
    required this.isFound,
    this.url,
    this.ip,
    this.port,
    this.message,
  });
}

/// Service that automatically detects the University Deanship Backend on any Wi-Fi network or Hotspot
class BackendDiscoveryService {
  static final BackendDiscoveryService _instance = BackendDiscoveryService._internal();
  factory BackendDiscoveryService() => _instance;
  BackendDiscoveryService._internal();

  final ValueNotifier<String?> activeBackendUrl = ValueNotifier<String?>(null);
  final ValueNotifier<bool> isScanning = ValueNotifier<bool>(false);
  RawDatagramSocket? _udpSocket;

  /// Main method: Probes UDP beacon and fast subnet scan in parallel
  Future<DiscoveryResult> discoverBackend({Duration timeout = const Duration(seconds: 3)}) async {
    isScanning.value = true;

    // 1. First test current ApiClient baseUrl if already set
    final currentBase = ApiClient().baseUrl;
    if (await _testEndpoint('$currentBase/api/v1/health', timeoutMs: 700)) {
      isScanning.value = false;
      activeBackendUrl.value = currentBase;
      return DiscoveryResult(
        isFound: true,
        url: currentBase,
        message: 'تم الاتصال بالخادم الحالي بنجاح',
      );
    }

    final completer = Completer<DiscoveryResult>();

    // 2. Start UDP Discovery Listener
    _startUdpDiscovery((discoveredUrl, ip, port) {
      if (!completer.isCompleted) {
        ApiClient().setBaseUrl(discoveredUrl);
        activeBackendUrl.value = discoveredUrl;
        isScanning.value = false;
        completer.complete(DiscoveryResult(
          isFound: true,
          url: discoveredUrl,
          ip: ip,
          port: port,
          message: 'تم اكتشاف الخادم تلقائياً عبر بروتوكول UDP Beacon',
        ));
      }
    });

    // 3. Fast Subnet Parallel Scanner
    unawaited(_runSubnetFastScan().then((foundUrl) {
      if (foundUrl != null && !completer.isCompleted) {
        ApiClient().setBaseUrl(foundUrl);
        activeBackendUrl.value = foundUrl;
        isScanning.value = false;
        completer.complete(DiscoveryResult(
          isFound: true,
          url: foundUrl,
          message: 'تم اكتشاف الخادم تلقائياً عبر فحص الشبكة المحلية السريع',
        ));
      }
    }));

    // Timeout fallback
    Future.delayed(timeout, () {
      if (!completer.isCompleted) {
        isScanning.value = false;
        _closeUdp();
        completer.complete(DiscoveryResult(
          isFound: false,
          url: ApiClient().baseUrl,
          message: 'تعذر الاكتشاف التلقائي. يرجى التأكد من تشغيل الخادم واتصال الجهاز بالشبكة.',
        ));
      }
    });

    final res = await completer.future;
    _closeUdp();
    return res;
  }

  /// Fast parallel probe of likely host candidates
  Future<String?> _runSubnetFastScan() async {
    final candidateIps = <String>{
      '192.168.8.49',
      '192.168.8.1',
      '10.55.165.233',
      '192.168.43.1', // Android Hotspot Gateway
      '192.168.1.1',
      '192.168.1.100',
      '192.168.0.1',
      '10.0.2.2', // Android Emulator Host
      '127.0.0.1',
    };

    // Dynamically derive current device's local subnet IPs
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            final prefix = '${parts[0]}.${parts[1]}.${parts[2]}';
            candidateIps.add('$prefix.1'); // Router/Host Gateway
            candidateIps.add('$prefix.49');
            candidateIps.add('$prefix.100');
            candidateIps.add('$prefix.2');
            candidateIps.add('$prefix.3');
          }
        }
      }
    } catch (_) {}

    // Test candidates in parallel
    final futures = candidateIps.map((ip) async {
      final url = 'http://$ip:3000';
      final ok = await _testEndpoint('$url/api/v1/health', timeoutMs: 800);
      return ok ? url : null;
    });

    final results = await Future.wait(futures);
    for (final r in results) {
      if (r != null) return r;
    }
    return null;
  }

  Future<bool> _testEndpoint(String healthUrl, {int timeoutMs = 800}) async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: Duration(milliseconds: timeoutMs),
        receiveTimeout: Duration(milliseconds: timeoutMs),
      ));
      final res = await dio.get<dynamic>(healthUrl);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void _startUdpDiscovery(void Function(String url, String ip, int port) onFound) async {
    try {
      _udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _udpSocket?.broadcastEnabled = true;

      _udpSocket?.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _udpSocket?.receive();
          if (datagram != null) {
            try {
              final text = utf8.decode(datagram.data);
              final json = jsonDecode(text) as Map<String, dynamic>;
              if (json['service'] == 'UNIVERSITY_DEANSHIP_BACKEND') {
                final ip = json['ip']?.toString() ?? datagram.address.address;
                final port = (json['port'] as num?)?.toInt() ?? 3000;
                final url = json['url']?.toString() ?? 'http://$ip:$port';
                onFound(url, ip, port);
              }
            } catch (_) {}
          }
        }
      });

      // Send broadcast probe
      final probe = utf8.encode('DISCOVER_DEANSHIP_BACKEND');
      final broadcastAddrs = [
        InternetAddress('255.255.255.255'),
        InternetAddress('192.168.8.255'),
        InternetAddress('192.168.43.255'),
        InternetAddress('10.55.165.255'),
      ];
      for (final addr in broadcastAddrs) {
        try {
          _udpSocket?.send(probe, addr, 8889);
        } catch (_) {}
      }
    } catch (_) {}
  }

  void _closeUdp() {
    try {
      _udpSocket?.close();
      _udpSocket = null;
    } catch (_) {}
  }
}
