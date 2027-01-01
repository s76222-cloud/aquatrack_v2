import 'package:aquatrack/main.dart';
import 'package:aquatrack/providers/auth_provider.dart';
import 'package:aquatrack/providers/hydration_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AquaTrack splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => HydrationProvider()),
        ],
        child: const AquaTrackApp(),
      ),
    );
    await tester.pump();

    expect(find.text('AquaTrack'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
