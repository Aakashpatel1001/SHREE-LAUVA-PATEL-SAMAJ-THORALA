import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lauva_samaj/core/theme/app_theme.dart';
import 'package:lauva_samaj/l10n/app_localizations.dart';
import 'package:lauva_samaj/providers/app_preferences_provider.dart';
import 'package:lauva_samaj/providers/locale_provider.dart';
import 'package:lauva_samaj/screens/home/main_shell.dart';
import 'package:lauva_samaj/screens/notices/notices_screen.dart';
import 'package:lauva_samaj/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('MainShell, Home and Profile render cleanly with zero overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final localeProvider = LocaleProvider();
    final appPrefsProvider = AppPreferencesProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<AppPreferencesProvider>.value(
            value: appPrefsProvider,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const MainShell(firebaseReady: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Home checks
    expect(find.text('શ્રી લેઉવા પટેલ સમાજ'), findsOneWidget);
    expect(find.text('સમાજ ભવન અને વાડી, થોરાળા'), findsOneWidget);
    expect(find.text('તાજેતરના સમાચાર અને સૂચનાઓ'), findsOneWidget);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    expect(find.text('આગામી કાર્યક્રમો'), findsOneWidget);

    // Tap Profile tab in footer
    await tester.tap(find.text('પ્રોફાઇલ'));
    await tester.pumpAndSettle();

    expect(find.text('મારું બુકિંગ'), findsOneWidget);
    expect(find.text('પરિવારના સભ્યો'), findsOneWidget);
  });

  testWidgets('Settings screen renders notifications & font size controls',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final localeProvider = LocaleProvider();
    final appPrefsProvider = AppPreferencesProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<AppPreferencesProvider>.value(
            value: appPrefsProvider,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(firebaseReady: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('નોટિફિકેશન સેટિંગ્સ'), findsOneWidget);
    expect(find.text('અક્ષરનું કદ (ફોન્ટ)'), findsOneWidget);
    expect(find.text('ભાષા'), findsNothing);
  });

  testWidgets('Notices screen supports New, Earlier and Mark all read buttons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final localeProvider = LocaleProvider();
    final appPrefsProvider = AppPreferencesProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<AppPreferencesProvider>.value(
            value: appPrefsProvider,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('gu'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const NoticesScreen(firebaseReady: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('નવી'), findsOneWidget);
    expect(find.text('અગાઉની'), findsOneWidget);
    expect(find.text('બધી વાંચી'), findsOneWidget);

    await tester.tap(find.text('બધી વાંચી'));
    await tester.pumpAndSettle();

    expect(find.text('બધી સૂચનાઓ વાંચી લીધી છે'), findsOneWidget);

    await tester.tap(find.text('અગાઉની'));
    await tester.pumpAndSettle();
    expect(find.text('વાર્ષિક સ્નેહમિલન અને વિદ્યાર્થી સન્માન સૂચના'), findsOneWidget);
  });
}
