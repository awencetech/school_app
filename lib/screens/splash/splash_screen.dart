import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/school_info.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/dummy_data_service.dart';
import '../../services/splash_config_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/splash_branding_content.dart';

/// Splash screen with founder image and school branding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.targetRoute});

  final String? targetRoute;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _hasNavigated = false;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), _navigateNext);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    // Prevent duplicate navigation calls
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final appState = context.read<AppState>();

    // Let route authorization inspect a fully loaded authentication state.
    try {
      await appState.initialization.timeout(const Duration(seconds: 6));
    } catch (e) {
      debugPrint('ERROR: AppState initialization failed: $e');
    }

    if (!mounted) return;

    // If a specific target route was requested, navigate there directly
    if (widget.targetRoute != null && widget.targetRoute != AppRoutes.splash) {
      Navigator.of(context).pushReplacementNamed(widget.targetRoute!);
      return;
    }

    // The welcome screen includes language choices, so first launch can go
    // there directly while preserving any restored signed-in session.
    final isLoggedIn = appState.isLoggedIn;

    late String nextRoute;
    if (!isLoggedIn) {
      // User is logged out, go to login/main page
      nextRoute = AppRoutes.main;
    } else {
      // User is logged in with language selected, go to main (which handles the dashboard routing)
      nextRoute = AppRoutes.main;
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.topBar,
              AppColors.primary,
              Color(0xFF1E2440),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 420;
                    final horizontalPadding = isCompact ? 20.0 : 32.0;

                    return Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: isCompact ? 20 : 32,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: FadeTransition(
                            opacity: _fadeAnim,
                            child: ScaleTransition(
                              scale: _scaleAnim,
                              child: FutureBuilder<SchoolInfo>(
                                future: DummyDataService.getSchoolInfo(),
                                builder: (context, snapshot) {
                                  final info = snapshot.data;
                                  final splashConfig = context
                                      .watch<SplashConfigService>();

                                  final titleText =
                                      splashConfig.title.isNotEmpty
                                          ? splashConfig.title
                                          : (info?.name.isNotEmpty == true
                                              ? info!.name
                                              : 'MMHS');
                                  final subtitleText =
                                      splashConfig.subtitle.isNotEmpty
                                          ? splashConfig.subtitle
                                          : (info?.motto ?? '');
                                  final since = splashConfig.since.trim();

                                  return SplashBrandingContent(
                                    title: titleText,
                                    subtitle: subtitleText,
                                    since: since,
                                    quote: splashConfig.quote,
                                    image: splashConfig.imageBase64,
                                    imageScale: splashConfig.imageScale,
                                    imageOffsetX: splashConfig.imageOffsetX,
                                    imageOffsetY: splashConfig.imageOffsetY,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 28),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
