import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';

void main() {
  testWidgets('Admin Web App loads and displays dashboard title', (WidgetTester tester) async {
    // Set standard web desktop viewport size
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();

    expect(find.text('لوحة المؤشرات والإحصائيات العامة'), findsOneWidget);
    expect(find.text('جامعة المستقبل'), findsOneWidget);
    expect(find.text('إجمالي الطلاب المسجلين'), findsOneWidget);
  });
}
