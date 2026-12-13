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

  testWidgets('LatinIndex renders Atlas on mobile and navigates across tabs',
          (WidgetTester tester) async {
        tester.view.physicalSize = const Size(420, 860);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CatalogRepository();
        await tester.runAsync(() => repo.loadCatalog());

        await tester.pumpWidget(LatinIndexApp(repository: repo));
        await tester.pumpAndSettle();

        expect(find.text('LatinIndex'), findsOneWidget);
        expect(find.text('Salsa'), findsOneWidget);
        expect(find.byType(NavigationBar), findsOneWidget);

        // Navigate to Rhythm Lab and verify player controls render cleanly.
        await tester.tap(find.text('Rhythm Lab').last);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Rhythm Lab'),
          ),
          findsOneWidget,
        );
        expect(find.text('Tap Tempo'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);

        await tester.tap(find.text('Compare').last);
        await tester.pumpAndSettle();
        expect(find.text('SUBGENRE A'), findsOneWidget);
        expect(find.text('SUBGENRE B'), findsOneWidget);
        expect(find.text('Test Both Rhythms'), findsOneWidget);

        await tester.tap(find.text('Artists').last);
        await tester.pumpAndSettle();
        expect(find.text('Celia Cruz'), findsOneWidget);

        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pumpAndSettle();
      });

  testWidgets(
      'LatinIndex uses extended NavigationRail on desktop and switches language',
          (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CatalogRepository();
        await tester.runAsync(() => repo.loadCatalog());

        await tester.pumpWidget(LatinIndexApp(repository: repo));
        await tester.pumpAndSettle();

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.extended, isTrue);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.text('Cultural Context'), findsOneWidget);

        // Switch language to Romanian via top bar switcher.
        await tester.tap(find.text('EN'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Română'));
        await tester.pumpAndSettle();

        expect(find.text('Context Cultural'), findsOneWidget);
        expect(find.text('RO'), findsOneWidget);
      });

  testWidgets('LatinIndex restores persisted locale and dark theme on restart',
          (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({
          'latinindex_locale': 'ro',
          'latinindex_theme_mode': 'dark',
        });

        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CatalogRepository();
        await tester.runAsync(() => repo.loadCatalog());

        await tester.pumpWidget(LatinIndexApp(repository: repo));
        await tester.pumpAndSettle();

        expect(find.text('Context Cultural'), findsOneWidget);
        expect(find.text('RO'), findsOneWidget);

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, ThemeMode.dark);
      });
}