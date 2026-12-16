import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ipodlauncher/core/settings/app_settings.dart';
import 'package:ipodlauncher/main.dart';

void main() {
  testWidgets('App boots and shows main menu', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = AppSettings(prefs);

    await tester.pumpWidget(RetroPodApp(settings: settings));
    await tester.pumpAndSettle();

    expect(find.text('iPod'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Ebook'), findsOneWidget);
    expect(find.text('Browser'), findsOneWidget);
    expect(find.text('All Apps'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
