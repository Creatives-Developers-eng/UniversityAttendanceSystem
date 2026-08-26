/// Device Activation Request DTO based on API_SPECIFICATION.md section 11.2
class DeviceActivationDto {
  final String code;
  final String deviceIdentifier;
  final String deviceFingerprint;

  const DeviceActivationDto({
    required this.code,
    required this.deviceIdentifier,
    required this.deviceFingerprint,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'device_identifier': deviceIdentifier,
      'device_fingerprint': deviceFingerprint,
    };
  }

  factory DeviceActivationDto.fromJson(Map<String, dynamic> json) {
    return DeviceActivationDto(
      code: json['code'] as String? ?? '',
      deviceIdentifier: json['device_identifier'] as String? ?? '',
      deviceFingerprint: json['device_fingerprint'] as String? ?? '',
    );
  }
}
