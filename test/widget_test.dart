import 'package:flutter_test/flutter_test.dart';

import 'package:chkaya/main.dart'; 

void main() {
  testWidgets('App launches and shows Login screen', (WidgetTester tester) async {
    
    await tester.pumpWidget(const ChikayaApp());

    expect(find.text('Chikaya App'), findsOneWidget);
  });
}