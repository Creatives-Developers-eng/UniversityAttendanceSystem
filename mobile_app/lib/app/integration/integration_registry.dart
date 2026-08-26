import 'biometric_adapter_bridge.dart';
import 'local_server_adapter_bridge.dart';

/// Central Integration Registry for Adapter Dependency Injection
///
/// Enables hot-swapping between Mock adapters (for development/testing)
/// and real adapters (when teammates deliver their implementations).
class IntegrationRegistry {
  static final IntegrationRegistry _instance = IntegrationRegistry._internal();
  factory IntegrationRegistry() => _instance;
  IntegrationRegistry._internal();

  IBiometricIntegrationAdapter? _biometricAdapter;
  ILocalServerIntegrationAdapter? _localServerAdapter;

  // ── Biometric Adapter ──

  /// Register a biometric adapter implementation
  void registerBiometric(IBiometricIntegrationAdapter adapter) {
    _biometricAdapter = adapter;
  }

  /// Get current biometric adapter (falls back to Mock if not registered)
  IBiometricIntegrationAdapter get biometric {
    _biometricAdapter ??= MockBiometricAdapter();
    return _biometricAdapter!;
  }

  // ── Local Server Adapter ──

  /// Register a local server adapter implementation
  void registerLocalServer(ILocalServerIntegrationAdapter adapter) {
    _localServerAdapter = adapter;
  }

  /// Get current local server adapter (falls back to Mock if not registered)
  ILocalServerIntegrationAdapter get localServer {
    _localServerAdapter ??= MockLocalServerAdapter();
    return _localServerAdapter!;
  }

  // ── Registry Management ──

  /// Check if a real (non-mock) biometric adapter has been registered
  bool get hasBiometricAdapter => _biometricAdapter != null && _biometricAdapter is! MockBiometricAdapter;

  /// Check if a real (non-mock) local server adapter has been registered
  bool get hasLocalServerAdapter => _localServerAdapter != null && _localServerAdapter is! MockLocalServerAdapter;

  /// Reset all adapters back to mock defaults
  void resetToDefaults() {
    _biometricAdapter = MockBiometricAdapter();
    _localServerAdapter = MockLocalServerAdapter();
  }
}
