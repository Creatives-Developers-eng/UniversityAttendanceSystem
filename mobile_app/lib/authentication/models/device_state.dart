/// Official Device States based on SYSTEM_STATES.md Section 2
enum DeviceState {
  /// هاتف لم يتم توثيقه أو ربطه بأي حساب مستخدم
  unregistered('Unregistered', 'غير مسجل'),

  /// الجهاز قيد التحقق من رمز التفعيل وبصمة الجهاز الرقمية
  pendingVerification('PendingVerification', 'بانتظار التحقق'),

  /// الجهاز مرتبط رسمياً بحساب مستخدم محدد ومصرح له بإجراء العمليات
  bound('Bound', 'مرتبط وموثق'),

  /// تم سحب توثيق الجهاز ومنعه من الاتصال بالنظام أو استضافة الجلسات
  revoked('Revoked', 'ملغى التوثيق');

  final String value;
  final String arabicLabel;

  const DeviceState(this.value, this.arabicLabel);

  static DeviceState fromString(String value) {
    return DeviceState.values.firstWhere(
      (e) => e.value.toLowerCase() == value.toLowerCase(),
      orElse: () => DeviceState.unregistered,
    );
  }
}
