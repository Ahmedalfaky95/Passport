import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passport/main.dart';

void main() {
  testWidgets('Shows the login screen when logged out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PassportApp());

    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
  });
}
