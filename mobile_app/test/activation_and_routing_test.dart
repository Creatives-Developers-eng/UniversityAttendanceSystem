import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mobile_app/app/routes.dart';
import 'package:mobile_app/authentication/guards/role_guard.dart';
import 'package:mobile_app/authentication/models/device_activation_dto.dart';
import 'package:mobile_app/authentication/models/device_state.dart';
import 'package:mobile_app/authentication/models/user_role.dart';
import 'package:mobile_app/authentication/models/user_session.dart';
import 'package:mobile_app/authentication/screens/activation_screen.dart';
import 'package:mobile_app/authentication/services/device_binding_service.dart';
import 'package:mobile_app/student/screens/student_home_screen.dart';
import 'package:mobile_app/delegate/screens/delegate_home_screen.dart';
import 'package:mobile_app/practical_teacher/screens/practical_teacher_home_screen.dart';
import 'package:mobile_app/theoretical_teacher/screens/theoretical_teacher_home_screen.dart';

void main() {
  group('Task 02: Activation & Role Routing Tests', () {
    late DeviceBindingService bindingService;

    setUp(() {
      bindingService = DeviceBindingService();
      bindingService.clearSession();
    });

    test('DeviceState enum values and parsing', () {
      expect(DeviceState.unregistered.value, 'Unregistered');
      expect(DeviceState.pendingVerification.value, 'PendingVerification');
      expect(DeviceState.bound.value, 'Bound');
      expect(DeviceState.revoked.value, 'Revoked');

      expect(DeviceState.fromString('Bound'), DeviceState.bound);
      expect(DeviceState.fromString('unregistered'), DeviceState.unregistered);
      expect(DeviceState.fromString('unknown'), DeviceState.unregistered);
    });

    test('UserRole enum codes and parsing', () {
      expect(UserRole.student.code, 'STUDENT');
      expect(UserRole.delegate.code, 'DELEGATE');
      expect(UserRole.practicalTeacher.code, 'PRACTICAL_TEACHER');
      expect(UserRole.theoreticalTeacher.code, 'THEORETICAL_TEACHER');
      expect(UserRole.admin.code, 'ADMIN');

      expect(UserRole.fromCode('DELEGATE'), UserRole.delegate);
      expect(UserRole.fromCode('practical_teacher'), UserRole.practicalTeacher);
      expect(UserRole.fromCode('INVALID'), UserRole.student);
    });

    test('DeviceActivationDto serialization and JSON contract', () {
      const dto = DeviceActivationDto(
        code: 'ACT-123456',
        deviceIdentifier: 'PHONE-UUID-001',
        deviceFingerprint: 'FP-SHA256-FINGERPRINT',
      );

      final json = dto.toJson();
      expect(json['code'], 'ACT-123456');
      expect(json['device_identifier'], 'PHONE-UUID-001');
      expect(json['device_fingerprint'], 'FP-SHA256-FINGERPRINT');

      final deserialized = DeviceActivationDto.fromJson(json);
      expect(deserialized.code, 'ACT-123456');
      expect(deserialized.deviceIdentifier, 'PHONE-UUID-001');
      expect(deserialized.deviceFingerprint, 'FP-SHA256-FINGERPRINT');
    });

    test('UserSession model JSON roundtrip and copyWith', () {
      final now = DateTime.now();
      final session = UserSession(
        userId: 'usr-100',
        username: 'ahmed_01',
        fullName: 'أحمد علي',
        role: UserRole.student,
        deviceState: DeviceState.bound,
        deviceId: 'dev-001',
        accessToken: 'access_token_jwt',
        refreshToken: 'refresh_token_jwt',
        boundAt: now,
      );

      expect(session.isBound, true);

      final json = session.toJson();
      final reconstructed = UserSession.fromJson(json);
      expect(reconstructed.userId, 'usr-100');
      expect(reconstructed.role, UserRole.student);
      expect(reconstructed.deviceState, DeviceState.bound);

      final updated = session.copyWith(role: UserRole.delegate);
      expect(updated.role, UserRole.delegate);
      expect(updated.userId, 'usr-100');
    });

    test('DeviceBindingService activation flow for all roles', () async {
      // 1. Student activation
      final studentResult = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: 'ACT-STU101',
          deviceIdentifier: 'DEV-1',
          deviceFingerprint: 'FP-1',
        ),
      );
      expect(studentResult.isSuccess, true);
      expect(studentResult.session?.role, UserRole.student);
      expect(bindingService.isDeviceBound, true);

      // 2. Delegate activation
      final delegateResult = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: 'ACT-DEL202',
          deviceIdentifier: 'DEV-2',
          deviceFingerprint: 'FP-2',
        ),
      );
      expect(delegateResult.isSuccess, true);
      expect(delegateResult.session?.role, UserRole.delegate);

      // 3. Practical Teacher activation
      final prtResult = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: 'ACT-PRT303',
          deviceIdentifier: 'DEV-3',
          deviceFingerprint: 'FP-3',
        ),
      );
      expect(prtResult.isSuccess, true);
      expect(prtResult.session?.role, UserRole.practicalTeacher);

      // 4. Theoretical Teacher activation
      final thtResult = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: 'ACT-THT404',
          deviceIdentifier: 'DEV-4',
          deviceFingerprint: 'FP-4',
        ),
      );
      expect(thtResult.isSuccess, true);
      expect(thtResult.session?.role, UserRole.theoreticalTeacher);

      // 5. Short invalid code
      final invalidResult = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: '123',
          deviceIdentifier: 'DEV-5',
          deviceFingerprint: 'FP-5',
        ),
      );
      expect(invalidResult.isSuccess, false);
      expect(invalidResult.errorMessage != null, true);
    });

    test('RoleGuard route mappings and permissions', () {
      expect(RoleGuard.getHomeRouteForRole(UserRole.student), AppRoutes.studentHome);
      expect(RoleGuard.getHomeRouteForRole(UserRole.delegate), AppRoutes.delegateHome);
      expect(RoleGuard.getHomeRouteForRole(UserRole.practicalTeacher), AppRoutes.practicalTeacherHome);
      expect(RoleGuard.getHomeRouteForRole(UserRole.theoreticalTeacher), AppRoutes.theoreticalTeacherHome);

      // Initial route with unbound vs bound session
      expect(RoleGuard.getInitialRoute(null), AppRoutes.activation);

      const unboundSession = UserSession(
        userId: '1',
        username: 'u',
        fullName: 'f',
        role: UserRole.student,
        deviceState: DeviceState.unregistered,
      );
      expect(RoleGuard.getInitialRoute(unboundSession), AppRoutes.activation);

      const boundSession = UserSession(
        userId: '1',
        username: 'u',
        fullName: 'f',
        role: UserRole.delegate,
        deviceState: DeviceState.bound,
      );
      expect(RoleGuard.getInitialRoute(boundSession), AppRoutes.delegateHome);

      // Permissions check
      expect(RoleGuard.canAccessRoute(UserRole.student, AppRoutes.studentHome), true);
      expect(RoleGuard.canAccessRoute(UserRole.student, AppRoutes.delegateHome), false);
      expect(RoleGuard.canAccessRoute(UserRole.delegate, AppRoutes.delegateHome), true);
      expect(RoleGuard.canAccessRoute(UserRole.practicalTeacher, AppRoutes.manualAttendance), true);
      expect(RoleGuard.canAccessRoute(null, AppRoutes.studentHome), false);
      expect(RoleGuard.canAccessRoute(null, AppRoutes.activation), true);
    });

    testWidgets('ActivationScreen executes activation and navigates to Student Home', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: AppRoutes.activation,
          routes: {
            AppRoutes.activation: (context) => const ActivationScreen(),
            AppRoutes.studentHome: (context) => const StudentHomeScreen(),
            AppRoutes.delegateHome: (context) => const DelegateHomeScreen(),
            AppRoutes.practicalTeacherHome: (context) => const PracticalTeacherHomeScreen(),
            AppRoutes.theoreticalTeacherHome: (context) => const TheoreticalTeacherHomeScreen(),
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تفعيل وتوثيق الهاتف الذكي'), findsOneWidget);

      // Enter Student activation code
      await tester.enterText(find.byType(TextField), 'ACT-STU101');
      await tester.tap(find.text('تفعيل وتوثيق الجهاز'));
      await tester.pumpAndSettle();

      // Verify that student home screen is opened
      expect(find.byType(StudentHomeScreen), findsOneWidget);
      expect(find.text('بوابة الطالب'), findsOneWidget);
    });
  });
}
