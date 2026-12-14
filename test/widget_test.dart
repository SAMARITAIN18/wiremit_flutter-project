import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wiremit_mobile/main.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  testWidgets('wallet added success screen is accessible', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
          create: (_) => AppState(),
          child: const MaterialApp(home: WalletAddedScreen())),
    );
    expect(find.text('Card added'), findsOneWidget);
    expect(find.text('Back to dashboard'), findsOneWidget);
  });

  testWidgets('component gallery exposes the reusable patterns',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    expect(find.text('Add to Google Wallet'), findsOneWidget);
    expect(find.text('Wiremit Visa'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(WmCameraFrame),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(WmCameraFrame), findsOneWidget);
  });
  testWidgets('dashboard repository failure offers a retry action',
      (tester) async {
    final state = AppState()..failDashboard = true;
    await state.refresh();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: DashboardScreen(onOpenCard: () {}, onVerify: () {}),
        ),
      ),
    );
    expect(find.textContaining('could not load your account'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
