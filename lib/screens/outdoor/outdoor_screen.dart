import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cards/doctor_showcase_card.dart';
import '../../cards/lab_tests_card.dart';
import '../../core/theme/colors.dart';
import '../../providers/outdoor_provider.dart';
import '../../widgets/clinic_header_bar.dart';
import '../../widgets/clinic_highlights_bar.dart';
import '../../widgets/clinic_intro_loader.dart';
import '../../widgets/marquee_ticker_bar.dart';

/// Main Outdoor digital signage screen for Manju Medical Stores & Digital Clinic.
class OutdoorScreen extends ConsumerStatefulWidget {
  const OutdoorScreen({super.key});

  @override
  ConsumerState<OutdoorScreen> createState() => _OutdoorScreenState();
}

class _OutdoorScreenState extends ConsumerState<OutdoorScreen> {
  Timer? _rotationTimer;
  Timer? _backendSyncTimer;
  Timer? _tickerLanguageTimer;
  Timer? _introTimer;
  bool _showIntro = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(outdoorProvider.notifier).refreshDoctorsFromBackend();
    });

    _introTimer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      setState(() => _showIntro = false);
    });

    _rotationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      final state = ref.read(outdoorProvider);
      if (state.isAutoRotating) {
        final notifier = ref.read(outdoorProvider.notifier);
        notifier.nextDoctor();
        notifier.nextLabTest();
      }
    });

    // Toggle top & bottom ticker bars between English (1 min) and Bengali (1 min).
    _tickerLanguageTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      ref.read(outdoorProvider.notifier).toggleTickerLanguage();
    });

    // Silently refresh doctor data from backend every 5 minutes without interrupting TV visuals.
    _backendSyncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!mounted) return;
      ref.read(outdoorProvider.notifier).refreshDoctorsFromBackend();
    });
  }

  @override
  void dispose() {
    _introTimer?.cancel();
    _rotationTimer?.cancel();
    _backendSyncTimer?.cancel();
    _tickerLanguageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(outdoorProvider);
    final notifier = ref.read(outdoorProvider.notifier);

    final categoryItems = state.categories
        .map(
          (c) => TickerItem(
            label: state.isTickerBengali ? c.title : c.titleEn,
            icon: c.icon,
          ),
        )
        .toList();

    final labTestItems = state.labTests
        .map(
          (t) => TickerItem(
            label: state.isTickerBengali ? t.name : t.nameEn,
            icon: t.icon,
          ),
        )
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFC8E6C9),
              Color(0xFFDCEDC8),
              Color(0xFFB3E5FC),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
          children: [
            ClinicHeaderBar(
              phone: state.clinicPhone,
              onPhoneTap: () {},
            ),
            MarqueeTickerBar(
              items: categoryItems,
              pillColor: AppColors.primaryGreen,
              backgroundColor: Colors.white,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  switchInCurve: Curves.easeInOutCubic,
                  switchOutCurve: Curves.easeInOutCubic,
                  transitionBuilder: (child, animation) {
                    final scale = Tween<double>(begin: 0.97, end: 1.0)
                        .animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: scale, child: child),
                    );
                  },
                  child: _showIntro
                      ? const ClinicIntroLoader(key: ValueKey('intro'))
                      : KeyedSubtree(
                          key: const ValueKey('main'),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final doctorCard = DoctorShowcaseCard(
                                doctor: state.currentDoctor,
                                isBengali: state.isBengali,
                                totalDoctors: state.doctors.length,
                                currentIndex: state.currentDoctorIndex,
                                onSelectDoctor: notifier.selectDoctor,
                              );

                              final labTestsCard = LabTestsCard(
                                labTest: state.currentLabTest,
                                isBengali: state.isLabTestBengali,
                                totalLabTests: state.labTests.length,
                                currentIndex: state.currentLabTestIndex,
                                onSelectLabTest: notifier.selectLabTest,
                                website: state.clinicWebsite,
                                onVisitTap: () {},
                              );

                              if (constraints.maxWidth >= 800) {
                                // 43-inch TV, Desktop, and 13-inch MacBook @ 150% zoom: 2-part layout
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(flex: 5, child: doctorCard),
                                    const SizedBox(width: 12),
                                    Expanded(flex: 5, child: labTestsCard),
                                  ],
                                );
                              }

                              // Mobile / Narrow Tablet: Vertical stack
                              return SingleChildScrollView(
                                child: Column(
                                  children: [
                                    SizedBox(height: 440, child: doctorCard),
                                    const SizedBox(height: 12),
                                    SizedBox(height: 360, child: labTestsCard),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ),
            ),
            ),
            const ClinicHighlightsBar(),
            MarqueeTickerBar(
              items: labTestItems,
              pillColor: AppColors.accentMagenta,
              backgroundColor: Colors.white,
            ),
          ],
        ),
      ),
      ),
    );
  }
}
