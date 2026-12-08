import 'package:flutter_test/flutter_test.dart';

import 'package:hk_asyn_futurebuilder/main.dart';

void main() {
  testWidgets('App shows the async exercise tabs', (tester) async {
    await tester.pumpWidget(const AsyncPracticeApp());

    expect(find.text('Async Practice'), findsOneWidget);
    expect(find.text('Posts'), findsOneWidget);
    expect(find.text('Countdown'), findsOneWidget);
    expect(find.text('Isolate'), findsOneWidget);
  });
}
