import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';

class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeProvider);
    final isMarathi = lang == AppLanguage.marathi;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [
                    AppTheme.darkBackgroundColor,
                    Color(0xFF24193E),
                    AppTheme.darkBackgroundColor,
                  ]
                : const [
                    AppTheme.lightBackgroundColor,
                    Color(0xFFFFE5EB),
                    Color(0xFFFFEDE6),
                  ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildNavBar(
                  context: context,
                  ref: ref,
                  isDark: isDark,
                  lang: lang,
                  themeMode: themeMode,
                ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroSection(
                            context: context,
                            isDark: isDark,
                            lang: lang,
                            isMarathi: isMarathi,
                          ),
                          const SizedBox(height: 36),
                          _buildInstrumentStrip(
                            context: context,
                            isDark: isDark,
                            lang: lang,
                          ),
                          const SizedBox(height: 44),
                          _buildFeaturesSection(
                            context: context,
                            isDark: isDark,
                            isMarathi: isMarathi,
                          ),
                          const SizedBox(height: 44),
                          _buildBottomCta(
                            context: context,
                            isDark: isDark,
                            isMarathi: isMarathi,
                          ),
                          const SizedBox(height: 28),
                          _buildFooter(isDark: isDark),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar({
    required BuildContext context,
    required WidgetRef ref,
    required bool isDark,
    required AppLanguage lang,
    required ThemeMode themeMode,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 600;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: (isDark ? AppTheme.darkBackgroundColor : Colors.white)
            .withValues(alpha: 0.75),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.cardBorderColor(context).withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Row(
            children: [
              // Brand Logo
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.music_note,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppTheme.primaryGradient.createShader(bounds),
                child: Text(
                  'RhythmSheet',
                  style: GoogleFonts.outfit(
                    fontSize: isCompact ? 19 : 23,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              // Language Toggle
              if (!isCompact)
                TextButton.icon(
                  icon: Icon(
                    Icons.language,
                    size: 18,
                    color: AppTheme.accentColor(context),
                  ),
                  label: Text(
                    AppStrings.get('lang_toggle', lang),
                    style: GoogleFonts.notoSansDevanagari(
                      color: AppTheme.accentColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () =>
                      ref.read(languageProvider.notifier).toggleLanguage(),
                ),
              // Theme Toggle
              IconButton(
                tooltip: AppStrings.get('theme_toggle', lang),
                icon: Icon(
                  themeMode == ThemeMode.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                  color: AppTheme.accentColor(context),
                ),
                onPressed: () =>
                    ref.read(themeProvider.notifier).toggleTheme(),
              ),
              const SizedBox(width: 6),
              // Login Button
              OutlinedButton(
                onPressed: () => context.go('/auth?mode=login'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accentColor(context),
                  side: BorderSide(color: AppTheme.accentColor(context)),
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 12 : 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Login',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Register Button
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.pinkAccent.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => context.go('/auth?mode=register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 14 : 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Register',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection({
    required BuildContext context,
    required bool isDark,
    required AppLanguage lang,
    required bool isMarathi,
  }) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient:
            isDark ? AppTheme.darkHeroGradient : AppTheme.lightHeroGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.cardBorderColor(context),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.pinkAccent.withValues(alpha: isDark ? 0.18 : 0.1),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          final leftColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.pinkAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.pinkAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.graphic_eq,
                      size: 15,
                      color: AppTheme.orangeAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isMarathi
                          ? 'लाइव्ह वाद्य व ताल स्टुडिओ'
                          : 'LIVE PERCUSSION & NOTATION STUDIO',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: isDark ? AppTheme.goldAccent : AppTheme.deepPink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                AppStrings.get('hero_title', lang),
                style: GoogleFonts.outfit(
                  fontSize: isWide ? 38 : 28,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.get('hero_subtitle', lang),
                style: GoogleFonts.notoSansDevanagari(
                  fontSize: 15,
                  height: 1.55,
                  color: isDark
                      ? AppTheme.textPrimaryDark.withValues(alpha: 0.85)
                      : AppTheme.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.pinkAccent.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/auth?mode=register'),
                      icon: const Icon(
                        Icons.person_add_alt_1,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        isMarathi ? 'नोंदणी करा (Register)' : 'Register Free',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/auth?mode=login'),
                    icon: Icon(
                      Icons.login,
                      size: 18,
                      color: isDark ? Colors.white : AppTheme.deepPink,
                    ),
                    label: Text(
                      isMarathi ? 'लॉगिन करा (Login)' : 'Login to Studio',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark ? Colors.white : AppTheme.deepPink,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.5)
                            : AppTheme.deepPink,
                        width: 1.4,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );

          final previewCard = _buildNotationPreviewCard(isDark: isDark);

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: leftColumn),
                const SizedBox(width: 28),
                Expanded(flex: 5, child: previewCard),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              leftColumn,
              const SizedBox(height: 24),
              previewCard,
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.04, end: 0);
  }

  Widget _buildNotationPreviewCard({required bool isDark}) {
    final blocks = [
      ('Mukhada', 'धा तिट | धा धा तिट', AppTheme.pinkAccent),
      ('Theka', 'धा धीं ना | ना तीं ना', AppTheme.orangeAccent),
      ('Lagga', 'ताकीट धीना | धागे तीना', AppTheme.tealAccent),
      ('Tihai', 'धा - धा | धा - धा | धा', AppTheme.purpleSectionColor),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkBackgroundColor.withValues(alpha: 0.88)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppTheme.pinkAccent.withValues(alpha: 0.28)
              : AppTheme.lightCardBorderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'LIVE SHEET PREVIEW',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '142 BPM • C#',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.orangeAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'देवश्री गणेशा (Tasha & Dholak)',
            style: GoogleFonts.notoSansDevanagari(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 12),
          ...blocks.map(
            (b) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: b.$3.withValues(alpha: isDark ? 0.14 : 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: b.$3.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: b.$3,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      b.$1,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      b.$2,
                      style: GoogleFonts.notoSansDevanagari(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstrumentStrip({
    required BuildContext context,
    required bool isDark,
    required AppLanguage lang,
  }) {
    final instruments = [
      (AppStrings.get('dholak', lang), Icons.music_note, AppTheme.pinkAccent),
      (AppStrings.get('tabla', lang), Icons.surround_sound, AppTheme.orangeAccent),
      (AppStrings.get('octapad', lang), Icons.grid_view_rounded, AppTheme.tealAccent),
      (AppStrings.get('congo', lang), Icons.album, AppTheme.purpleSectionColor),
      (AppStrings.get('tasha', lang), Icons.celebration, AppTheme.goldAccent),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BUILT FOR PERCUSSIONISTS & MUSIC CLUBS',
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color:
                isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: instruments
              .map(
                (inst) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: inst.$3.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(inst.$2, size: 17, color: inst.$3),
                      const SizedBox(width: 8),
                      Text(
                        inst.$1,
                        style: GoogleFonts.notoSansDevanagari(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildFeaturesSection({
    required BuildContext context,
    required bool isDark,
    required bool isMarathi,
  }) {
    final features = [
      (
        Icons.grid_on_rounded,
        isMarathi ? 'डायनॅमिक मेझर ग्रिड्स' : 'Measure Grid Editor',
        isMarathi
            ? '८-मात्रा ब्लॉक्स, रिपीट बार्स आणि सेक्शन मार्कर्ससह रिदम शीट तयार करा.'
            : 'Build structured 8-beat measure blocks, repeat bars, and section headers in seconds.',
        AppTheme.pinkAccent,
      ),
      (
        Icons.translate_rounded,
        isMarathi ? 'मराठी बोल नोटेशन' : 'Marathi Bol Support',
        isMarathi
            ? 'देवनागरी आणि इंग्लिश बोल सहज लिहा व पॅटर्न संदर्भ तक्ता वापरा.'
            : 'Write Devanagari & English Bol phrases cleanly with reusable pattern reference tables.',
        AppTheme.orangeAccent,
      ),
      (
        Icons.speed_rounded,
        isMarathi ? 'लाइव्ह परफॉर्मन्स व्ह्यू' : 'Live Stage & Metronome',
        isMarathi
            ? 'रिअल-टाइम BPM टेम्पो, स्केल ट्रान्सपोज आणि स्टेजसाठी सुटसुटीत मांडणी.'
            : 'Adjust BPM tempo, transpose scales, and read stage-friendly sheets during rehearsal.',
        AppTheme.tealAccent,
      ),
      (
        Icons.library_music_rounded,
        isMarathi ? 'ऑडिओ लायब्ररी व बोल ध्वनी' : 'Audio Sync & Bol Synth',
        isMarathi
            ? 'लोकल ऑडिओ ट्रॅक्स अपलोड करा, गाणी शोधा आणि बोल स्ट्रोक प्रिव्ह्यू ऐका.'
            : 'Upload local tracks, search songs, and preview synthesized Bol strokes directly in-app.',
        AppTheme.purpleSectionColor,
      ),
      (
        Icons.picture_as_pdf_rounded,
        isMarathi ? 'झटपट PDF एक्सपोर्ट' : 'Printable PDF Export',
        isMarathi
            ? 'एका क्लिकवर टॅब्लेट आणि प्रिंटसाठी स्वच्छ A4 लँडस्केप PDF तयार करा.'
            : 'Generate clean A4 landscape PDF rhythm sheets with Devanagari fonts in one click.',
        AppTheme.goldAccent,
      ),
      (
        Icons.history_rounded,
        isMarathi ? 'सराव व संपादन इतिहास' : 'Notation History',
        isMarathi
            ? 'तुमची अलीकडे उघडलेली व संपादित केलेली गाणी एकाच डॅशबोर्डवर पहा.'
            : 'Jump back into recently viewed or edited rhythm sheets right from your dashboard.',
        AppTheme.deepPink,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMarathi ? 'मुख्य वैशिष्ट्ये' : 'EVERYTHING YOU NEED FOR REHEARSAL',
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color:
                isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 920 ? 3 : (width >= 580 ? 2 : 1);
            const spacing = 14.0;
            final cardWidth = (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: features
                  .map(
                    (f) => SizedBox(
                      width: cardWidth,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.cardBorderColor(context),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: f.$4.withValues(alpha: isDark ? 0.08 : 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: f.$4.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(f.$1, color: f.$4, size: 22),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              f.$2,
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppTheme.textPrimaryDark
                                    : AppTheme.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              f.$3,
                              style: GoogleFonts.notoSansDevanagari(
                                fontSize: 13,
                                height: 1.5,
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ).animate().fadeIn(delay: 120.ms, duration: 420.ms);
  }

  Widget _buildBottomCta({
    required BuildContext context,
    required bool isDark,
    required bool isMarathi,
  }) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.pinkAccent.withValues(alpha: 0.35),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 680;
          final textContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMarathi
                    ? 'तुमचा रिदम सराव सुरू करायला तयार आहात का?'
                    : 'Ready to organize your rhythm sheets?',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isMarathi
                    ? 'नवीन खाते तयार करा किंवा लॉगिन करून डॅशबोर्डवर जा.'
                    : 'Create a free account or sign in to access your dashboard, instruments, and sheets.',
                style: GoogleFonts.notoSansDevanagari(
                  fontSize: 13.5,
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
              ),
            ],
          );

          final buttons = Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: () => context.go('/auth?mode=login'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accentColor(context),
                  side: BorderSide(color: AppTheme.accentColor(context)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Login',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: () => context.go('/auth?mode=register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Register Now',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: textContent),
                const SizedBox(width: 20),
                buttons,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              textContent,
              const SizedBox(height: 18),
              buttons,
            ],
          );
        },
      ),
    );
  }

  Widget _buildFooter({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: Text(
          'RhythmSheet • Music Club Notation & Performance',
          style: GoogleFonts.outfit(
            fontSize: 12,
            color:
                isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
        ),
      ),
    );
  }
}
