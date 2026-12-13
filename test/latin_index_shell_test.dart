import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latinindex/main.dart';
import 'package:latinindex/services/catalog_repository.dart';
import 'package:latinindex/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await binding.runAsync(() async {
      LatinIndexTheme.light();
      LatinIndexTheme.dark();
      await GoogleFonts.pendingFonts();
    });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('navigates across shell tabs and toggles theme and locale', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = CatalogRepository();
    await tester.runAsync(() => repo.loadCatalog());

    await tester.pumpWidget(LatinIndexApp(repository: repo));
    await tester.pumpAndSettle();

    // Switch to Rhythm Lab and verify controls.
    await tester.tap(find.text('Rhythm Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Tap Tempo'), findsOneWidget);
    expect(find.text('Accents only'), findsOneWidget);
    expect(find.text('Swing'), findsOneWidget);

    // Switch to Compare and Artists tabs.
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('SUBGENRE A'), findsOneWidget);

    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();
    expect(find.text('Celia Cruz'), findsAtLeastNWidgets(1));

    // Toggle theme mode and switch locale to Romanian.
    final initialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final initialMode = initialApp.themeMode;

    await tester.tap(find.byIcon(
      initialMode == ThemeMode.dark
          ? Icons.light_mode_outlined
          : Icons.dark_mode_outlined,
    ));
    await tester.pumpAndSettle();

    final updatedApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(updatedApp.themeMode, isNot(equals(initialMode)));

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Română'));
    await tester.pumpAndSettle();
    expect(find.text('RO'), findsOneWidget);

    // Flush any pending GoogleFonts system font relayout callbacks before dispose.
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
  });
}
