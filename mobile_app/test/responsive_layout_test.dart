import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/authentication/screens/activation_screen.dart';
import 'package:mobile_app/student/screens/student_home_screen.dart';
import 'package:mobile_app/delegate/screens/delegate_home_screen.dart';
import 'package:mobile_app/practical_teacher/screens/practical_teacher_home_screen.dart';
import 'package:mobile_app/theoretical_teacher/screens/theoretical_teacher_home_screen.dart';

void main() {
  const deviceSizes = <String, Size>{
    'Small Phone (320x568)': Size(320, 568),
    'Standard Phone (375x812)': Size(375, 812),
    'Large Phone (414x896)': Size(414, 896),
    'Tablet/Phablet (600x960)': Size(600, 960),
    'Landscape Mode (812x375)': Size(812, 375),
  };

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );
  }

  group('Multi-Device Screen Size Responsiveness Tests', () {
    for (final entry in deviceSizes.entries) {
      final deviceName = entry.key;
      final size = entry.value;

      testWidgets('ActivationScreen renders on $deviceName without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(const ActivationScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(ActivationScreen), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on $deviceName');
      });

      testWidgets('StudentHomeScreen renders on $deviceName without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(const StudentHomeScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(StudentHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on $deviceName');
      });

      testWidgets('DelegateHomeScreen renders on $deviceName without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(const DelegateHomeScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(DelegateHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on $deviceName');
      });

      testWidgets('PracticalTeacherHomeScreen renders on $deviceName without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(const PracticalTeacherHomeScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(PracticalTeacherHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on $deviceName');
      });

      testWidgets('TheoreticalTeacherHomeScreen renders on $deviceName without overflow', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(const TheoreticalTeacherHomeScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(TheoreticalTeacherHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'RenderFlex overflow detected on $deviceName');
      });
    }
  });
}
