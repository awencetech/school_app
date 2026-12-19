import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:provider/provider.dart';

import 'generated/l10n/app_localizations.dart';
import 'models/language_option.dart';
import 'routes/app_router.dart';
import 'routes/app_routes.dart';
import 'screens/splash/splash_screen.dart';
import 'services/app_state.dart';
import 'services/app_route_observer.dart';
import 'services/school_config_service.dart';
import 'services/splash_config_service.dart';
import 'services/user_menu_state.dart';
import 'theme/app_theme.dart';
import 'widgets/adaptive_role_shell.dart';

class _QuillLocalizationsDelegate
    extends LocalizationsDelegate<FlutterQuillLocalizations> {
  const _QuillLocalizationsDelegate();

  @override
  Future<FlutterQuillLocalizations> load(Locale locale) {
    final quillLocale = locale.languageCode == 'ta'
        ? const Locale('en')
        : locale;
    return FlutterQuillLocalizations.delegate.load(quillLocale);
  }

  @override
  bool isSupported(Locale locale) =>
      const {'en', 'hi', 'ta'}.contains(locale.languageCode);

  @override
  bool shouldReload(_QuillLocalizationsDelegate old) => false;
}

class _WebStartupDestination extends StatefulWidget {
  const _WebStartupDestination({required this.targetRoute});

  final String targetRoute;

  @override
  State<_WebStartupDestination> createState() =>
      _WebStartupDestinationState();
}

class _WebStartupDestinationState extends State<_WebStartupDestination> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate());
  }

  Future<void> _navigate() async {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final appState = context.read<AppState>();
    try {
      await appState.initialization.timeout(const Duration(seconds: 6));
    } catch (_) {
      // The app can continue to the unauthenticated destination.
    }

    if (!mounted) return;

    final target = widget.targetRoute;
    final roleDestination =
        AppRoutes.dashboardForRole(appState.currentUserRole);
    final isGenericStart = target == AppRoutes.main ||
        target == AppRoutes.splash ||
        target.isEmpty;

    final destination = appState.isLoggedIn && roleDestination != null
        ? (isGenericStart ? roleDestination : target)
        : (isGenericStart ? AppRoutes.main : target);

    Navigator.of(context).pushReplacementNamed(destination);
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Colors.white,
    child: SizedBox.expand(),
  );
}

/// Root widget for MMHS.
class SchoolApp extends StatelessWidget {
  const SchoolApp({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => SplashConfigService()),
        ChangeNotifierProvider(create: (_) => SchoolConfigService()),
        ChangeNotifierProvider(create: (_) => UserMenuState()),
      ],
      child: Consumer<AppState>(
        builder: (context, appState, child) => MaterialApp(
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'MMHS',
          theme: AppTheme.light,
          builder: (context, navigator) => navigator == null
              ? const SizedBox.shrink()
              : AdaptiveRoleShell(
                  navigatorKey: _navigatorKey,
                  child: navigator,
                ),
          locale: Locale(appState.selectedLanguage?.code ?? 'en'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            const _QuillLocalizationsDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          // Mobile keeps the branded splash. Web starts directly at the
          // existing app destination and avoids the splash route entirely.
          initialRoute: kIsWeb ? AppRoutes.main : AppRoutes.splash,
          onGenerateInitialRoutes: (initialRouteName) {
            AppRouter.markSplashShown();
            if (kIsWeb) {
              return [
                PageRouteBuilder<void>(
                  settings: RouteSettings(name: initialRouteName),
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      _WebStartupDestination(targetRoute: initialRouteName),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) => child,
                ),
              ];
            }
            return [
              PageRouteBuilder(
                settings: const RouteSettings(name: AppRoutes.splash),
                pageBuilder: (context, animation, secondaryAnimation) =>
                    SplashScreen(targetRoute: initialRouteName),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) => child,
              ),
            ];
          },
          onGenerateRoute: AppRouter.onGenerateRoute,
          navigatorObservers: [appRouteObserver],
        ),
      ),
    );
  }
}
