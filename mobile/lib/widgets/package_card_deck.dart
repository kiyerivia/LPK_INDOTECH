import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class DeckCardPalette {
  final Color bg;
  final Color border;
  final Color ink;
  final Color muted;
  final Color ctaBg;
  final Color ctaInk;
  final Color tagBg;
  final Color tagInk;
  final bool dark;

  const DeckCardPalette({
    required this.bg,
    required this.border,
    required this.ink,
    required this.muted,
    required this.ctaBg,
    required this.ctaInk,
    required this.tagBg,
    required this.tagInk,
    required this.dark,
  });
}

/// Stacked fanned package card deck without menu pills above it.
/// Users can swipe horizontally, tap peeking side cards, or use the dot controls
/// to bring any package forward, then tap the front card or "Lihat Paket" to open its full popup.
class PackageCardDeck extends StatefulWidget {
  final List<DrivingPackage> packages;
  final ValueChanged<DrivingPackage> onSelectPackage;

  static const List<DeckCardPalette> palettes = [
    DeckCardPalette(
      bg: Color(0xF0FFFFFF),
      border: Color(0xFFC8DCF4),
      ink: Color(0xFF0D1B2A),
      muted: Color(0xFF475C78),
      ctaBg: Color(0xFF0E3B75),
      ctaInk: Color(0xFFFFFFFF),
      tagBg: Color(0xFFE3EFFD),
      tagInk: Color(0xFF0E3B75),
      dark: false,
    ),
    DeckCardPalette(
      bg: Color(0xFFEAF3FE),
      border: Color(0xFFB3CEF0),
      ink: Color(0xFF0D1B2A),
      muted: Color(0xFF455D7B),
      ctaBg: Color(0xFF1D6CE0),
      ctaInk: Color(0xFFFFFFFF),
      tagBg: Color(0xFFD6E6FC),
      tagInk: Color(0xFF0B2E5E),
      dark: false,
    ),
    DeckCardPalette(
      bg: Color(0xFFF3F8FF),
      border: Color(0xFFBFD7F5),
      ink: Color(0xFF0D1B2A),
      muted: Color(0xFF455D7B),
      ctaBg: Color(0xFFF6C445),
      ctaInk: Color(0xFF0D1B2A),
      tagBg: Color(0xFFDCEBFE),
      tagInk: Color(0xFF0E3B75),
      dark: false,
    ),
    DeckCardPalette(
      bg: Color(0xFFE2EEFC),
      border: Color(0xFFA7C6EC),
      ink: Color(0xFF0D1B2A),
      muted: Color(0xFF3E5573),
      ctaBg: Color(0xFF0E3B75),
      ctaInk: Color(0xFFFFFFFF),
      tagBg: Color(0xFFCDE1FB),
      tagInk: Color(0xFF072146),
      dark: false,
    ),
    DeckCardPalette(
      bg: Color(0xFF0B2E5E),
      border: Color(0xFF2B6CB0),
      ink: Color(0xFFF8FBFF),
      muted: Color(0xFFBDD4F2),
      ctaBg: Color(0xFFF6C445),
      ctaInk: Color(0xFF0D1B2A),
      tagBg: Color(0xFF15488A),
      tagInk: Color(0xFFF6C445),
      dark: true,
    ),
  ];

  static DeckCardPalette paletteForPackage(
    DrivingPackage pkg,
    List<DrivingPackage> pool,
  ) {
    final idx = pool.indexWhere((p) => p.id == pkg.id);
    return palettes[(idx >= 0 ? idx : 0) % palettes.length];
  }

  const PackageCardDeck({
    super.key,
    required this.packages,
    required this.onSelectPackage,
  });

  @override
  State<PackageCardDeck> createState() => _PackageCardDeckState();
}

class _PackageCardDeckState extends State<PackageCardDeck> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    final popularIdx = widget.packages.indexWhere((p) => p.isPopular);
    _selectedIndex = popularIdx >= 0 ? popularIdx : 0;
  }

  @override
  void didUpdateWidget(covariant PackageCardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packages.length != widget.packages.length &&
        _selectedIndex >= widget.packages.length) {
      _selectedIndex = 0;
    }
  }

  void _selectIndex(int index) {
    if (widget.packages.isEmpty) return;
    final clamped = index.clamp(0, widget.packages.length - 1);
    if (_selectedIndex == clamped) return;
    setState(() => _selectedIndex = clamped);
  }

  void _stepSelection(int delta) {
    final len = widget.packages.length;
    if (len == 0) return;
    setState(() => _selectedIndex = (_selectedIndex + delta + len) % len);
  }

  /// Maps each item into a balanced circular slot around 0 (center front).
  int _relativeSlot(int index, int count) {
    if (count <= 1) return 0;
    if (count == 2) {
      if (index == _selectedIndex) return 0;
      return index > _selectedIndex ? 1 : -1;
    }
    final half = count ~/ 2;
    return ((index - _selectedIndex + half + count) % count) - half;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.packages.isEmpty) return const SizedBox.shrink();
    final count = widget.packages.length;
    final safeIndex = _selectedIndex.clamp(0, count - 1);

    // Sort so back-most cards paint first and active card (rel == 0) paints last on top.
    final sortedIndices = List<int>.generate(count, (i) => i)
      ..sort((a, b) {
        final da = _relativeSlot(a, count).abs();
        final db = _relativeSlot(b, count).abs();
        if (da != db) return db.compareTo(da);
        return _relativeSlot(a, count).compareTo(_relativeSlot(b, count));
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Interactive Fanned Floating Card Deck (no top text pill menu)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onHorizontalDragEnd: (details) {
              final vx = details.primaryVelocity ?? 0;
              if (vx < -180) {
                _stepSelection(1);
              } else if (vx > 180) {
                _stepSelection(-1);
              }
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                final double cardW = (maxW * 0.80).clamp(248.0, 298.0);
                final double cardH = 342.0;
                final double deckH = 372.0;
                final double centerLeft = (maxW - cardW) / 2;
                final double availMargin = math.max(0.0, centerLeft - 2);
                final double maxRel = (count ~/ 2).clamp(1, 3).toDouble();
                final double stepX = (availMargin / maxRel).clamp(12.0, 22.0);

                return SizedBox(
                  width: maxW,
                  height: deckH,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: sortedIndices.map((idx) {
                      final pkg = widget.packages[idx];
                      final rel = _relativeSlot(idx, count);
                      final isFront = rel == 0;
                      final depth = rel.abs();

                      final double dx = rel * stepX;
                      final double dy = isFront ? 0.0 : 8.0 + (depth * 5.0);
                      final double scale = isFront
                          ? 1.0
                          : (1.0 - depth * 0.055).clamp(0.84, 0.96);
                      final double turns = isFront ? 0.0 : (rel * 0.013);
                      final palette = PackageCardDeck
                          .palettes[idx % PackageCardDeck.palettes.length];

                      return AnimatedPositioned(
                        key: ValueKey('deck-${pkg.id}'),
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutBack,
                        left: centerLeft + dx,
                        top: 6 + dy,
                        width: cardW,
                        height: cardH,
                        child: AnimatedScale(
                          scale: scale,
                          duration: const Duration(milliseconds: 360),
                          curve: Curves.easeOutBack,
                          child: AnimatedRotation(
                            turns: turns,
                            alignment: Alignment.bottomCenter,
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutBack,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (!isFront) {
                                  _selectIndex(idx);
                                } else {
                                  widget.onSelectPackage(pkg);
                                }
                              },
                              child: _DeckCardSurface(
                                package: pkg,
                                palette: palette,
                                isFront: isFront,
                                onChoose: () => widget.onSelectPackage(pkg),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ),

        // Tactile minimal pager (prev arrow + indicator dots + next arrow)
        if (count > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  key: const ValueKey('deck-prev'),
                  onTap: () => _stepSelection(-1),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.68),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ...List.generate(count, (idx) {
                  final pkg = widget.packages[idx];
                  final active = idx == safeIndex;
                  return GestureDetector(
                    key: ValueKey('deck-dot-${pkg.id}'),
                    onTap: () => _selectIndex(idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  );
                }),
                const SizedBox(width: 10),
                GestureDetector(
                  key: const ValueKey('deck-next'),
                  onTap: () => _stepSelection(1),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.68),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DeckCardSurface extends StatelessWidget {
  final DrivingPackage package;
  final DeckCardPalette palette;
  final bool isFront;
  final VoidCallback onChoose;

  const _DeckCardSurface({
    required this.package,
    required this.palette,
    required this.isFront,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    final title = package.id.endsWith('BASIC')
        ? '${package.name} / Melancarkan'
        : package.name;
    final perSessionK = (package.price / package.sessions / 1000).round();
    final summaryText = package.cardSummary.isNotEmpty
        ? package.cardSummary
        : package.description;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette.dark
                  ? [
                      palette.bg.withValues(alpha: isFront ? 0.88 : 0.76),
                      AppColors.primary.withValues(alpha: isFront ? 0.82 : 0.70),
                    ]
                  : [
                      Colors.white.withValues(alpha: isFront ? 0.74 : 0.56),
                      palette.bg.withValues(alpha: isFront ? 0.56 : 0.42),
                    ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: palette.dark
                  ? Colors.white.withValues(alpha: 0.34)
                  : Colors.white.withValues(alpha: isFront ? 0.88 : 0.65),
              width: isFront ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(
                  alpha: isFront ? 0.18 : 0.09,
                ),
                blurRadius: isFront ? 24 : 12,
                offset: Offset(0, isFront ? 10 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: palette.tagBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.directions_car_rounded,
                  color: palette.tagInk,
                  size: 17,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      softWrap: true,
                      style: TextStyle(
                        color: palette.ink.withValues(
                          alpha: isFront ? 1.0 : 0.55,
                        ),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    if (isFront) ...[
                      const SizedBox(height: 2),
                      Text(
                        package.durationLabel,
                        softWrap: true,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isFront) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: palette.tagBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    package.isPopular ? 'Populer' : package.category.shortLabel,
                    style: TextStyle(
                      color: palette.tagInk,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: isFront
                  ? Column(
                      key: ValueKey('deck-body-${package.id}'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 2,
                                    children: [
                                      Text(
                                        formatRupiah(package.price),
                                        style: TextStyle(
                                          color: palette.ink,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        '~Rp ${perSessionK}rb/sesi',
                                        style: TextStyle(
                                          color: palette.muted,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Divider(
                                  height: 1,
                                  color: palette.dark
                                      ? Colors.white.withValues(alpha: 0.14)
                                      : AppColors.borderSubtle,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  summaryText,
                                  softWrap: true,
                                  style: TextStyle(
                                    color: palette.muted,
                                    fontSize: 11.5,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...package.features
                                    .take(3)
                                    .map(
                                      (f) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 2,
                                              ),
                                              child: Icon(
                                                Icons.check_rounded,
                                                size: 13,
                                                color: palette.tagInk,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                f,
                                                softWrap: true,
                                                style: TextStyle(
                                                  color: palette.ink,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.25,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          key: ValueKey('deck-cta-${package.id}'),
                          onTap: onChoose,
                          child: Container(
                            width: double.infinity,
                            height: 40,
                            decoration: BoxDecoration(
                              color: palette.ctaBg,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Lihat Paket',
                              style: TextStyle(
                                color: palette.ctaInk,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }
}
