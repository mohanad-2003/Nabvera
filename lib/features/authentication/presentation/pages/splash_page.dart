import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nabvera/core/localization/generated/app_localizations.dart';
import 'package:nabvera/core/routing/app_routes.dart';
import 'package:nabvera/core/storage/preferences_service.dart';
import 'package:nabvera/core/theme/app_colors.dart';
import 'package:nabvera/features/authentication/data/firebase_auth_service.dart';

const _background = Color(0xFF080D15);
const _portraitScrim = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0x45080D15),
    Colors.transparent,
    Color(0xD9080D15),
    _background,
  ],
  stops: [0, 0.43, 0.72, 1],
);
const _wideScrim = LinearGradient(
  begin: AlignmentDirectional.centerStart,
  end: AlignmentDirectional.centerEnd,
  colors: [
    _background,
    Color(0xE6080D15),
    Color(0x33080D15),
    Colors.transparent,
  ],
  stops: [0, 0.24, 0.53, 1],
);

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _brandOpacity;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addStatusListener(_onEntranceStatus);
    _brandOpacity = _entrance
        .drive(
          CurveTween(curve: const Interval(0, 0.32, curve: Curves.easeOut)),
        )
        .drive(Tween(begin: 0.72, end: 1.0));
    _entrance.forward();
  }

  void _onEntranceStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;

    final preferences = ref.read(preferencesServiceProvider);
    if (!preferences.onboardingComplete) {
      context.go(AppRoutes.onboarding);
      return;
    }

    final signedIn = ref.read(firebaseAuthServiceProvider).currentUser != null;
    if (!signedIn) {
      context.go(AppRoutes.login);
      return;
    }

    context.go(
      preferences.biometricEnabled ? AppRoutes.biometricUnlock : AppRoutes.home,
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= 540 &&
                constraints.maxWidth > constraints.maxHeight * 1.25;

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/splash_training_studio.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: wide ? _wideScrim : _portraitScrim,
                  ),
                ),
                SafeArea(
                  child: _SplashForeground(
                    wide: wide,
                    opacity:
                        reduceMotion
                            ? const AlwaysStoppedAnimation(1.0)
                            : _brandOpacity,
                    progress: reduceMotion ? null : _entrance,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SplashForeground extends StatelessWidget {
  const _SplashForeground({
    required this.wide,
    required this.opacity,
    required this.progress,
  });

  final bool wide;
  final Animation<double> opacity;
  final Animation<double>? progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 500;
        final inset =
            wide ? (constraints.maxWidth * 0.06).clamp(24.0, 96.0) : 20.0;
        final maxWidth =
            wide ? (constraints.maxWidth * 0.41).clamp(200.0, 390.0) : 420.0;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Align(
              alignment:
                  wide
                      ? AlignmentDirectional.centerStart
                      : Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: compact ? 18 : 36,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: FadeTransition(
                    opacity: opacity,
                    child: _SplashBrand(
                      wide: wide,
                      compact: compact,
                      progress: progress,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SplashBrand extends StatelessWidget {
  const _SplashBrand({
    required this.wide,
    required this.compact,
    required this.progress,
  });

  final bool wide;
  final bool compact;
  final Animation<double>? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final progress = this.progress;
    final textAlign = wide ? TextAlign.start : TextAlign.center;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xE1192534),
            border: Border.all(color: const Color(0x407FA9E0)),
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
          ),
          child: SizedBox.square(
            dimension: compact ? 52 : 66,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset(
                'assets/app_logo.png',
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 10 : 16),
        Semantics(
          header: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.splashBrandName.toUpperCase(),
              maxLines: 1,
              style: text.headlineLarge?.copyWith(
                color: Colors.white,
                fontSize: compact ? 32 : 42,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: compact ? 2 : 3,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 14 : 22),
        if (progress != null) ...[
          ExcludeSemantics(
            child: SizedBox(
              width: 88,
              child: AnimatedBuilder(
                animation: progress,
                builder:
                    (context, child) => LinearProgressIndicator(
                      value: progress.value,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(2),
                      backgroundColor: const Color(0xFF253348),
                      color: const Color(0xFF75AAFF),
                    ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          l10n.loadingLabel,
          textAlign: textAlign,
          style: text.labelSmall?.copyWith(
            color: AppColors.textMutedDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
