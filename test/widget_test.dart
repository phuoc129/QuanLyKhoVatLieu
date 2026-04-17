import 'package:flutter_test/flutter_test.dart';

import 'package:tuongtacnguoimay/src/app.dart';

void main() {
  testWidgets('Warehouse shell renders dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const WarehouseApp());
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Quản lý kho'), findsWidgets);
  });
}
