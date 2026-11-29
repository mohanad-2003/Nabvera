import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nabvera/core/localization/generated/app_localizations.dart';
import 'package:nabvera/core/routing/app_routes.dart';
import 'package:nabvera/core/storage/preferences_service.dart';
import 'package:nabvera/core/theme/app_colors.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.accent,
    required this.icon,
    required this.kicker,
    required this.title,
    required this.description,
    this.note,
    this.imageAlignment = const Alignment(0, -0.55),
  });

  final String image;
  final Alignment imageAlignment;
  final Color accent;
  final IconData icon;
  final String kicker;
  final String title;
  final String description;
  final String? note;
}

class OnboardingCarouselPage extends ConsumerStatefulWidget {
  const OnboardingCarouselPage({super.key});

  @override
  ConsumerState<OnboardingCarouselPage> createState() =>
      _OnboardingCarouselPageState();
}

class _OnboardingCarouselPageState
    extends ConsumerState<OnboardingCarouselPage> {
  final _controller = PageController();
  int _currentIndex = 0;

  void _finish() {
    ref.read(preferencesServiceProvider).setOnboardingComplete(true);
    context.go(AppRoutes.login);
  }

  void _goToPage(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
      return;
    }
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = [
      _OnboardingSlide(
        image: 'assets/onboarding/onboarding_start.png',
        accent: const Color(0xFF93BEFF),
        icon: Icons.flag_outlined,
        kicker: l10n.onboardingSlide1Kicker,
        title: l10n.onboardingSlide1Title,
        description: l10n.onboardingSlide1Description,
      ),
      _OnboardingSlide(
        image: 'assets/onboarding/onboarding_workout.png',
        accent: const Color(0xFFC5B5FF),
        icon: Icons.fitness_center_rounded,
        kicker: l10n.onboardingSlide2Kicker,
        title: l10n.onboardingSlide2Title,
        description: l10n.onboardingSlide2Description,
      ),
      _OnboardingSlide(
        image: 'assets/onboarding/onboarding_progress.png',
        accent: AppColors.aquaBlue,
        icon: Icons.insights_rounded,
        kicker: l10n.onboardingSlide3Kicker,
        title: l10n.onboardingSlide3Title,
        description: l10n.onboardingSlide3Description,
        note: l10n.onboardingSetupTimeNote,
        imageAlignment: const Alignment(0, 0.25),
      ),
    ];
    final accent = slides[_currentIndex].accent;
    final isLast = _currentIndex == slides.length - 1;
    final duration =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.midnight,
        body: AnimatedContainer(
          duration: duration,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1,
              colors: [
                Color.alphaBlend(
                  accent.withValues(alpha: 0.12),
                  AppColors.midnight,
                ),
                AppColors.midnight,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final sidePadding =
                        constraints.maxWidth < 360 ? 16.0 : 24.0;
                    final compact = constraints.maxHeight < 640;

                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        sidePadding,
                        compact ? 4 : 12,
                        sidePadding,
                        compact ? 10 : 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/app_logo.png',
                                width: 36,
                                height: 36,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.onboardingBrand,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _finish,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.textMutedDark,
                                  minimumSize: const Size(48, 48),
                                ),
                                child: Text(l10n.onboardingSkip),
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 6 : 14),
                          Expanded(
                            child: PageView.builder(
                              controller: _controller,
                              allowImplicitScrolling: true,
                              itemCount: slides.length,
                              onPageChanged:
                                  (index) =>
                                      setState(() => _currentIndex = index),
                              itemBuilder:
                                  (context, index) =>
                                      _SlidePage(slide: slides[index]),
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 14),
                          _OnboardingControls(
                            count: slides.length,
                            index: _currentIndex,
                            accent: accent,
                            duration: duration,
                            spacing: compact ? 10 : 14,
                            label:
                                isLast
                                    ? l10n.onboardingGetStarted
                                    : l10n.onboardingNext,
                            onNext:
                                isLast
                                    ? _finish
                                    : () => _goToPage(_currentIndex + 1),
                            onBack:
                                _currentIndex == 0
                                    ? null
                                    : () => _goToPage(_currentIndex - 1),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingControls extends StatelessWidget {
  const _OnboardingControls({
    required this.count,
    required this.index,
    required this.accent,
    required this.duration,
    required this.spacing,
    required this.label,
    required this.onNext,
    this.onBack,
  });

  final int count;
  final int index;
  final Color accent;
  final Duration duration;
  final double spacing;
  final String label;
  final VoidCallback onNext;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: duration,
                        height: 3,
                        decoration: BoxDecoration(
                          color:
                              i == index
                                  ? accent
                                  : i < index
                                  ? AppColors.textMutedDark
                                  : AppColors.darkOutline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: spacing),
            Row(
              spacing: 10,
              children: [
                if (onBack != null)
                  IconButton.outlined(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: onBack,
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                      fixedSize: const Size.square(52),
                      side: const BorderSide(color: AppColors.darkOutline),
                      shape: shape,
                    ),
                    icon: const BackButtonIcon(),
                  ),
                Expanded(
                  child: FilledButton(
                    onPressed: onNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.actionBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: shape,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SlidePage extends StatelessWidget {
  const _SlidePage({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 660 ||
            (constraints.maxWidth >= 480 && constraints.maxHeight < 340);
        final compact = constraints.maxHeight < 480;
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final artFraction = switch (constraints.maxHeight) {
          < 480 => 0.53,
          < 560 => 0.64,
          _ => 0.70,
        };
        final artHeight =
            sideBySide
                ? constraints.maxHeight.clamp(120.0, 580.0)
                : math.min(
                  constraints.maxWidth * 1.25,
                  (constraints.maxHeight *
                          artFraction /
                          textScale.clamp(1.0, 1.6))
                      .clamp(96.0, 510.0),
                );

        final art = SizedBox(
          height: artHeight,
          width: double.infinity,
          child: _SlideArtwork(slide: slide),
        );
        final copy = _SlideCopy(
          slide: slide,
          headlineSize: sideBySide ? (compact ? 28 : 46) : (compact ? 29 : 38),
        );

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Align(
              alignment: sideBySide ? Alignment.center : Alignment.topCenter,
              child:
                  sideBySide
                      ? Row(
                        children: [
                          Expanded(child: art),
                          SizedBox(width: compact ? 20 : 44),
                          Expanded(child: copy),
                        ],
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          art,
                          SizedBox(height: compact ? 12 : 22),
                          copy,
                        ],
                      ),
            ),
          ),
        );
      },
    );
  }
}

class _SlideArtwork extends StatelessWidget {
  const _SlideArtwork({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            slide.image,
            fit: BoxFit.cover,
            alignment: slide.imageAlignment,
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x540B0E14), Colors.transparent],
              ),
            ),
          ),
          PositionedDirectional(
            top: 12,
            start: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xE0161B24),
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(13),
              ),
              child: SizedBox.square(
                dimension: 42,
                child: Icon(slide.icon, color: slide.accent, size: 22),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideCopy extends StatelessWidget {
  const _SlideCopy({required this.slide, required this.headlineSize});

  final _OnboardingSlide slide;
  final double headlineSize;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final note = slide.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          slide.kicker,
          style: text.labelMedium?.copyWith(
            color: slide.accent,
            fontWeight: FontWeight.w800,
            letterSpacing:
                Directionality.of(context) == TextDirection.rtl ? 0 : 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            slide.title,
            style: text.headlineMedium?.copyWith(
              color: Colors.white,
              fontSize: headlineSize,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          slide.description,
          style: text.bodyMedium?.copyWith(
            color: AppColors.textMutedDark,
            height: 1.45,
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.schedule_rounded, color: slide.accent, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  note,
                  style: text.bodySmall?.copyWith(
                    color: slide.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
