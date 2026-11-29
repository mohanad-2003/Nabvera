import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nabvera/core/localization/generated/app_localizations.dart';
import 'package:nabvera/core/routing/app_routes.dart';
import 'package:nabvera/core/storage/preferences_service.dart';
import 'package:nabvera/features/authentication/presentation/pages/onboarding_carousel_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _loginMarker = Key('loginRoute');

Future<PreferencesService> _openOnboarding(
  WidgetTester tester, {
  required Locale locale,
  required Size size,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingCarouselPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const Scaffold(key: _loginMarker),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return PreferencesService(preferences);
}

void main() {
  testWidgets('Next, back and get started work on a narrow phone', (
    tester,
  ) async {
    final preferences = await _openOnboarding(
      tester,
      locale: const Locale('en'),
      size: const Size(320, 568),
      textScale: 1.6,
    );
    final context = tester.element(find.byType(OnboardingCarouselPage));
    final l10n = AppLocalizations.of(context);
    final next = find.widgetWithText(FilledButton, l10n.onboardingNext);

    expect(find.text(l10n.onboardingSlide1Title).hitTestable(), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingSlide2Title).hitTestable(), findsOneWidget);

    await tester.tap(
      find.byTooltip(MaterialLocalizations.of(context).backButtonTooltip),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingSlide1Title).hitTestable(), findsOneWidget);

    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text(l10n.onboardingSlide3Title).hitTestable(), findsOneWidget);
    expect(preferences.onboardingComplete, isFalse);
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.onboardingGetStarted),
    );
    await tester.pumpAndSettle();
    expect(preferences.onboardingComplete, isTrue);
    expect(find.byKey(_loginMarker), findsOneWidget);
  });

  testWidgets('Arabic supports swiping and skipping in landscape', (
    tester,
  ) async {
    final preferences = await _openOnboarding(
      tester,
      locale: const Locale('ar'),
      size: const Size(568, 320),
    );
    final context = tester.element(find.byType(OnboardingCarouselPage));
    final l10n = AppLocalizations.of(context);
    expect(Directionality.of(context), TextDirection.rtl);

    await tester.drag(find.byType(PageView), const Offset(330, 0));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingSlide2Title).hitTestable(), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, l10n.onboardingSkip));
    await tester.pumpAndSettle();
    expect(preferences.onboardingComplete, isTrue);
    expect(find.byKey(_loginMarker), findsOneWidget);
  });
}
