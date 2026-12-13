import 'package:flutter_test/flutter_test.dart';
import 'package:smart_iot_app/main.dart';

void main() {
  testWidgets('Smart IoT dashboard loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartIoTApp());

    expect(find.text('Smart IoT Dashboard'), findsOneWidget);
    expect(find.text('Welcome to your Smart Home'), findsOneWidget);
    expect(find.text('Temperature'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
  });
}
