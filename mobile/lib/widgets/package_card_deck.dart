import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

/// Stacked fanned package selector inspired by tactile invitation card decks.
/// Selecting a menu pill or tapping a peeking card smoothly floats that package
/// to the front to display its pricing, description, and inclusions.
class PackageCardDeck extends StatefulWidget {
  final List<DrivingPackage> packages;
  final ValueChanged<DrivingPackage> onSelectPackage;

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
  late List<GlobalKey> _pillKeys;

  static const List<_DeckPalette> _palettes = [
    _DeckPalette(
      bg: Color(0xFFFFFDF9),
      border: Color(0xFFE5DDD0),
      ink: Color(0xFF1F1D1A),
      muted: Color(0xFF6B655E),
      ctaBg: Color(0xFFF3C64F),
      ctaInk: Color(0xFF1F1D1A),
      tagBg: Color(0xFFF2ECE1),
      tagInk: Color(0xFF8C231E),
      dark: false,
    ),
    _DeckPalette(
      bg: Color(0xFFF8F1E5),
      border: Color(0xFFE2D3BA),
      ink: Color(0xFF1F1D1A),
      muted: Color(0xFF6A6155),
      ctaBg: Color(0xFFF3C64F),
      ctaInk: Color(0xFF1F1D1A),
      tagBg: Color(0xFFEDE1CE),
      tagInk: Color(0xFF8C231E),
      dark: false,
    ),
    _DeckPalette(
      bg: Color(0xFFFDF4DC),
      border: Color(0xFFE7CE92),
      ink: Color(0xFF1F1D1A),
      muted: Color(0xFF695D44),
      ctaBg: Color(0xFFB3302A),
      ctaInk: Color(0xFFFFFFFF),
      tagBg: Color(0xFFF4E1B2),
      tagInk: Color(0xFF8C231E),
      dark: false,
    ),
    _DeckPalette(
      bg: Color(0xFFFAECE8),
      border: Color(0xFFE6C2B8),
      ink: Color(0xFF1F1D1A),
      muted: Color(0xFF6B5550),
      ctaBg: Color(0xFFF3C64F),
      ctaInk: Color(0xFF1F1D1A),
      tagBg: Color(0xFFF3DBD4),
      tagInk: Color(0xFF8C231E),
      dark: false,
    ),
    _DeckPalette(
      bg: Color(0xFF282320),
      border: Color(0xFF423B36),
      ink: Color(0xFFFAF6F0),
      muted: Color(0xFFC2B9B0),
      ctaBg: Color(0xFFF3C64F),
      ctaInk: Color(0xFF1F1D1A),
      tagBg: Color(0xFF3A332F),
      tagInk: Color(0xFFF3C64F),
      dark: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final popularIdx = widget.packages.indexWhere((p) => p.isPopular);
    _selectedIndex = popularIdx >= 0 ? popularIdx : 0;
    _pillKeys = List.generate(widget.packages.length, (_) => GlobalKey());
  }

  @override
  void didUpdateWidget(covariant PackageCardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packages.length != widget.packages.length) {
      _pillKeys = List.generate(widget.packages.length, (_) => GlobalKey());
      if (_selectedIndex >= widget.packages.length) {
        _selectedIndex = 0;
      }
    }
  }

  void _scrollPillIntoView(int idx) {
    if (idx < 0 || idx >= _pillKeys.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _pillKeys[idx].currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _selectIndex(int index) {
    if (widget.packages.isEmpty) return;
    final clamped = index.clamp(0, widget.packages.length - 1);
    if (_selectedIndex == clamped) return;
    setState(() => _selectedIndex = clamped);
    _scrollPillIntoView(clamped);
  }

  void _stepSelection(int delta) {
    final len = widget.packages.length;
    if (len == 0) return;
    final next = (_selectedIndex + delta + len) % len;
    setState(() => _selectedIndex = next);
    _scrollPillIntoView(next);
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
        // Top Package Menu Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: List.generate(count, (idx) {
              final pkg = widget.packages[idx];
              final selected = idx == safeIndex;
              return Padding(
                key: _pillKeys[idx],
                padding: EdgeInsets.only(right: idx == count - 1 ? 0 : 6),
                child: GestureDetector(
                  key: ValueKey('package-pill-${pkg.id}'),
                  onTap: () => _selectIndex(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.borderSubtle,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      pkg.name,
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),

        // Interactive Fanned Floating Card Deck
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
                final double cardW = (maxW * 0.72).clamp(218.0, 276.0);
                final double cardH = 294.0;
                final double deckH = 326.0;
                final double centerLeft = (maxW - cardW) / 2;
                final double availMargin = math.max(0.0, centerLeft - 4);
                final double maxRel = (count ~/ 2).clamp(1, 3).toDouble();
                final double stepX = (availMargin / maxRel).clamp(14.0, 34.0);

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
                      final palette = _palettes[idx % _palettes.length];

                      return AnimatedPositioned(
                        key: ValueKey('deck-${pkg.id}'),
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutBack,
                        left: centerLeft + dx,
                        top: 6 + dy,
                        width: cardW,
                        height: cardH,
                        child: AnimatedScale(
                          scale: scale,
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutBack,
                          child: AnimatedRotation(
                            turns: turns,
                            alignment: Alignment.bottomCenter,
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.easeOutBack,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (!isFront) {
                                  _selectIndex(idx);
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
      ],
    );
  }
}

class _DeckCardSurface extends StatelessWidget {
  final DrivingPackage package;
  final _DeckPalette palette;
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border, width: isFront ? 1.4 : 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF1F1D1A,
            ).withValues(alpha: isFront ? 0.18 : 0.09),
            blurRadius: isFront ? 22 : 10,
            offset: Offset(0, isFront ? 10 : 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                      package.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink.withValues(
                          alpha: isFront ? 1.0 : 0.55,
                        ),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (isFront)
                      Text(
                        package.id.endsWith('BASIC')
                            ? 'Melancarkan • ${package.durationLabel}'
                            : package.durationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              if (isFront)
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
          ),
          const SizedBox(height: 10),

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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                formatRupiah(package.price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.ink,
                                  fontSize: 19.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Text(
                              '~${formatRupiah((package.price / package.sessions).round())}/sesi',
                              style: TextStyle(
                                color: palette.muted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Divider(
                          height: 1,
                          color: palette.dark
                              ? Colors.white.withValues(alpha: 0.14)
                              : AppColors.borderSubtle,
                        ),
                        const SizedBox(height: 9),
                        Text(
                          package.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: palette.tagInk,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        f,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.ink,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        const Spacer(),
                        GestureDetector(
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
                              'Pilih ${package.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _DeckPalette {
  final Color bg;
  final Color border;
  final Color ink;
  final Color muted;
  final Color ctaBg;
  final Color ctaInk;
  final Color tagBg;
  final Color tagInk;
  final bool dark;

  const _DeckPalette({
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
