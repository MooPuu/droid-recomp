import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Active Liquid Glass Theme Notifier ('light', 'midnight', 'oled', 'emerald')
final ValueNotifier<String> appThemeNotifier = ValueNotifier<String>('light');

/// Pure W3C SVG Vector Icon Widget & Multi-Theme ExodeUI Liquid Glass UI Kit Components.
class AppSvgIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const AppSvgIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.color,
  });

  static const Map<String, String> _svgBodies = {
    'explore': '<circle cx="12" cy="12" r="10"/><polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76"/>',
    'grid': '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/>',
    'memory': '<rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><path d="M9 1v3M15 1v3M9 20v3M15 20v3M20 9h3M20 14h3M1 9h3M1 14h3"/>',
    'gamepad': '<rect x="2" y="6" width="20" height="12" rx="4"/><path d="M6 12h4M8 10v4"/><circle cx="15" cy="11" r="1" fill="currentColor"/><circle cx="17.5" cy="13" r="1" fill="currentColor"/>',
    'search': '<circle cx="11" cy="11" r="7"/><path d="m20 20-4.35-4.35"/>',
    'bolt': '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    'glass': '<path d="M12 2.69l5.66 5.66a8 8 0 1 1-11.31 0z"/><path d="M9.5 14.5a3.5 3.5 0 0 0 5 0"/>',
    'globe': '<circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/>',
    'download': '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>',
    'play': '<polygon points="5 3 19 12 5 21 5 3" fill="currentColor"/>',
    'bookmark': '<path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/>',
    'bookmark_fill': '<path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" fill="currentColor"/>',
    'star': '<polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>',
    'star_fill': '<polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" fill="currentColor"/>',
    'check': '<polyline points="20 6 9 17 4 12"/>',
    'check_circle': '<path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/>',
    'alert': '<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
    'info': '<circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/>',
    'folder': '<path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/>',
    'copy': '<rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>',
    'share': '<circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><line x1="8.59" y1="13.51" x2="15.42" y2="17.49"/><line x1="15.41" y1="6.51" x2="8.59" y2="10.49"/>',
    'qr': '<rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="3" height="3"/><path d="M19 14h2v2M14 19h3v2M19 19h2v2"/>',
    'compare': '<line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/>',
    'chart': '<path d="M21.21 15.89A10 10 0 1 1 8 2.83"/><path d="M22 12A10 10 0 0 0 12 2v10z"/>',
    'dice': '<rect x="3" y="3" width="18" height="18" rx="3"/><circle cx="8.5" cy="8.5" r="1.2" fill="currentColor"/><circle cx="15.5" cy="8.5" r="1.2" fill="currentColor"/><circle cx="12" cy="12" r="1.2" fill="currentColor"/><circle cx="8.5" cy="15.5" r="1.2" fill="currentColor"/><circle cx="15.5" cy="15.5" r="1.2" fill="currentColor"/>',
    'clock': '<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    'layers': '<polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/>',
    'disc': '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="3"/>',
    'terminal': '<polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/>',
    'plus': '<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
    'trash': '<polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
    'close': '<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    'arrow_back': '<line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/>',
    'chevron_right': '<polyline points="9 18 15 12 9 6"/>',
    'external': '<path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/>',
    'shield': '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
    'sync': '<polyline points="23 4 23 10 17 10"/><polyline points="1 20 1 14 7 14"/><path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"/>',
    'swap': '<polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/>',
    'sliders': '<line x1="4" y1="21" x2="4" y2="14"/><line x1="4" y1="10" x2="4" y2="3"/><line x1="12" y1="21" x2="12" y2="12"/><line x1="12" y1="8" x2="12" y2="3"/><line x1="20" y1="21" x2="20" y2="16"/><line x1="20" y1="12" x2="20" y2="3"/><line x1="1" y1="14" x2="7" y2="14"/><line x1="9" y1="8" x2="15" y2="8"/><line x1="17" y1="16" x2="23" y2="16"/>',
    'battery': '<rect x="1" y="6" width="18" height="12" rx="2"/><line x1="23" y1="13" x2="23" y2="11"/>',
    'thermometer': '<path d="M14 14.76V3.5a2.5 2.5 0 0 0-5 0v11.26a4.5 4.5 0 1 0 5 0z"/>',
    'sparkles': '<path d="M12 3l1.9 4.6L18.5 9.5l-4.6 1.9L12 16l-1.9-4.6L5.5 9.5l4.6-1.9L12 3z"/><path d="M19 15l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9.9-2.1z"/>',
    'radar': '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/><line x1="12" y1="12" x2="19" y2="5"/>',
    'code': '<polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/>',
    'pin': '<path d="M12 17v5"/><path d="M9 10.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1z"/>',
    'book': '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>',
    'phone': '<rect x="5" y="2" width="14" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/>',
    'computer': '<rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/>',
    'storage': '<ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/>',
    'link': '<path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>',
    'sort': '<line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="15" y2="12"/><line x1="3" y1="18" x2="9" y2="18"/>',
    'tools': '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
    'bag': '<path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/>',
    'more': '<circle cx="5" cy="12" r="1.5" fill="currentColor"/><circle cx="12" cy="12" r="1.5" fill="currentColor"/><circle cx="19" cy="12" r="1.5" fill="currentColor"/>',
    'palette': '<circle cx="13.5" cy="6.5" r="1" fill="currentColor"/><circle cx="17.5" cy="10.5" r="1" fill="currentColor"/><circle cx="8.5" cy="7.5" r="1" fill="currentColor"/><circle cx="6.5" cy="12.5" r="1" fill="currentColor"/><path d="M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.93 0 1.5-.68 1.5-1.5 0-.39-.15-.74-.39-1.01-.23-.26-.38-.61-.38-.99 0-.83.67-1.5 1.5-1.5H16c3.31 0 6-2.69 6-6 0-4.96-4.49-9-10-9z"/>',
    'moon': '<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>',
  };

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final hex = '#${(effectiveColor.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final body = (_svgBodies[name] ?? _svgBodies['sparkles']!).replaceAll('currentColor', hex);
    final rawSvg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
    return Opacity(
      opacity: effectiveColor.opacity.clamp(0.0, 1.0),
      child: SvgPicture.string(rawSvg, width: size, height: size),
    );
  }
}

/// Exclusive ExodeUI Liquid Glass Animated Color-Spheres Wallpaper
/// Gently drifts vivid Azure, Coral-Orange, Iris-Violet, Gold & Emerald spheres over a warm #F4EDE4 pearl canvas
/// so every frosted glass card, capsule, and dock visibly bends & refracts the colors behind it!
class LiquidGlassBackdrop extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const LiquidGlassBackdrop({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<LiquidGlassBackdrop> createState() => _LiquidGlassBackdropState();
}

class _LiquidGlassBackdropState extends State<LiquidGlassBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return ValueListenableBuilder<String>(
      valueListenable: appThemeNotifier,
      builder: (context, themeKey, _) {
        final List<Color> canvasColors;
        final double sphereScale;
        switch (themeKey) {
          case 'midnight':
            canvasColors = const [Color(0xFF060C18), Color(0xFF0B162C), Color(0xFF081224)];
            sphereScale = 0.34;
            break;
          case 'oled':
            canvasColors = const [Color(0xFF000000), Color(0xFF020306), Color(0xFF000000)];
            sphereScale = 0.18;
            break;
          case 'emerald':
            canvasColors = const [Color(0xFF03100C), Color(0xFF07221A), Color(0xFF041813)];
            sphereScale = 0.34;
            break;
          default:
            canvasColors = const [Color(0xFFF6EFE6), Color(0xFFF2EAE0), Color(0xFFEAF1F8)];
            sphereScale = 0.76;
        }
        return AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final t = _ctrl.value;
            final dx1 = math.sin(t * math.pi) * 26;
            final dy1 = math.cos(t * math.pi) * 22;
            return Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: canvasColors,
                    ),
                  ),
                ),
                Positioned(
                  top: -70 + dy1,
                  left: -80 + dx1,
                  child: _sphere(290, const Color(0xFFFF6833), const Color(0xFFF45520), sphereScale),
                ),
                Positioned(
                  top: -50 - dy1,
                  right: -75 - dx1,
                  child: _sphere(270, const Color(0xFF905CFF), const Color(0xFF7438F5), sphereScale),
                ),
                Positioned(
                  bottom: -60 - dy1,
                  left: 40 - dx1,
                  child: _sphere(340, const Color(0xFF249BFF), const Color(0xFF007AFF), sphereScale),
                ),
                Positioned(
                  bottom: -70 + dy1,
                  left: -60,
                  child: _sphere(200, const Color(0xFFFFE047), const Color(0xFFFFC700), sphereScale),
                ),
                Positioned(
                  bottom: -75,
                  right: -55 + dx1,
                  child: _sphere(200, const Color(0xFF3CD87E), const Color(0xFF24B864), sphereScale),
                ),
                child!,
              ],
            );
          },
          child: widget.child,
        );
      },
    );
  }

  Widget _sphere(double size, Color inner, Color mid, double alphaScale) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              inner.withOpacity((0.85 * alphaScale).clamp(0.0, 1.0)),
              mid.withOpacity((0.60 * alphaScale).clamp(0.0, 1.0)),
              mid.withOpacity(0.0),
            ],
            stops: const [0.0, 0.62, 1.0],
          ),
        ),
      ),
    );
  }
}

/// ExodeUI Liquid Glass Capsule Surface (Adapts across Light, Midnight, OLED & Emerald Glass!)
class LiquidGlassCapsule extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const LiquidGlassCapsule({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final themeKey = appThemeNotifier.value;
    final List<Color> gradColors;
    final Color rimColor;
    if (isLight) {
      gradColors = [Colors.white.withOpacity(0.74), Colors.white.withOpacity(0.44), Colors.white.withOpacity(0.62)];
      rimColor = Colors.white.withOpacity(0.90);
    } else if (themeKey == 'oled') {
      gradColors = [const Color(0xFF181A22).withOpacity(0.82), const Color(0xFF0C0E14).withOpacity(0.68), const Color(0xFF14161E).withOpacity(0.76)];
      rimColor = Colors.white.withOpacity(0.16);
    } else if (themeKey == 'emerald') {
      gradColors = [const Color(0xFF0E3026).withOpacity(0.74), const Color(0xFF071E18).withOpacity(0.54), const Color(0xFF0B2820).withOpacity(0.66)];
      rimColor = const Color(0xFF6EE7B7).withOpacity(0.28);
    } else {
      gradColors = [const Color(0xFF162442).withOpacity(0.74), const Color(0xFF0D172C).withOpacity(0.54), const Color(0xFF121F3A).withOpacity(0.66)];
      rimColor = const Color(0xFF93C5FD).withOpacity(0.25);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradColors,
            ),
            border: Border.all(color: rimColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isLight ? 0.09 : 0.36),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Compact ExodeUI Floating Pill Tab Bar + Detached Circular Search Orb (Multi-Theme Liquid Glass!)
class ExodeFloatingGlassDock extends StatelessWidget {
  final int currentIndex;
  final List<({String icon, String label})> tabs;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onSearchTap;

  const ExodeFloatingGlassDock({
    super.key,
    required this.currentIndex,
    required this.tabs,
    required this.onSelectTab,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final primary = Theme.of(context).colorScheme.primary;
    final onSurf = Theme.of(context).colorScheme.onSurface;
    final themeKey = appThemeNotifier.value;
    final List<Color> barGrad = isLight
        ? [Colors.white.withOpacity(0.72), Colors.white.withOpacity(0.42), Colors.white.withOpacity(0.60)]
        : themeKey == 'oled'
            ? [const Color(0xFF181A24).withOpacity(0.86), const Color(0xFF0A0C10).withOpacity(0.74), const Color(0xFF14161E).withOpacity(0.82)]
            : themeKey == 'emerald'
                ? [const Color(0xFF0C2E24).withOpacity(0.80), const Color(0xFF061B15).withOpacity(0.64), const Color(0xFF0A261E).withOpacity(0.74)]
                : [const Color(0xFF14223E).withOpacity(0.80), const Color(0xFF0B1528).withOpacity(0.64), const Color(0xFF101D36).withOpacity(0.74)];
    final Color rimColor = isLight ? Colors.white.withOpacity(0.92) : primary.withOpacity(0.28);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: barGrad,
                      ),
                      border: Border.all(color: rimColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isLight ? 0.14 : 0.45),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (i) {
                        final selected = i == currentIndex;
                        final item = tabs[i];
                        final fg = selected ? primary : onSurf;
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelectTab(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: selected
                                    ? LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: isLight
                                            ? [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.76)]
                                            : [primary.withOpacity(0.26), primary.withOpacity(0.14)],
                                      )
                                    : null,
                                border: selected
                                    ? Border.all(color: isLight ? Colors.white : primary.withOpacity(0.55), width: 1.1)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppSvgIcon(item.icon, size: 17, color: fg),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.8,
                                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                                      color: fg,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSearchTap,
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: barGrad,
                      ),
                      border: Border.all(color: rimColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isLight ? 0.14 : 0.45),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AppSvgIcon('search', size: 19, color: onSurf),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pure ISO/IEC 18004 QR Code Version 5-L SVG Generator for Flutter
class QrCodeSvgWidget extends StatelessWidget {
  final String data;
  final double size;

  const QrCodeSvgWidget({
    super.key,
    required this.data,
    this.size = 168,
  });

  static final Uint8List _gfExp = _initGf().$1;
  static final Uint8List _gfLog = _initGf().$2;

  static (Uint8List, Uint8List) _initGf() {
    final exp = Uint8List(512);
    final log = Uint8List(256);
    int x = 1;
    for (int i = 0; i < 255; i++) {
      exp[i] = x;
      log[x] = i;
      x <<= 1;
      if ((x & 0x100) != 0) x ^= 0x11d;
    }
    for (int i = 255; i < 512; i++) {
      exp[i] = exp[i - 255];
    }
    return (exp, log);
  }

  static int _gfMul(int a, int b) => (a == 0 || b == 0) ? 0 : _gfExp[_gfLog[a] + _gfLog[b]];

  static Uint8List _rsEncode(Uint8List msg, int ecLen) {
    List<int> gen = [1];
    for (int i = 0; i < ecLen; i++) {
      final next = List<int>.filled(gen.length + 1, 0);
      for (int j = 0; j < gen.length; j++) {
        next[j] ^= gen[j];
        next[j + 1] ^= _gfMul(gen[j], _gfExp[i]);
      }
      gen = next;
    }
    final rem = Uint8List(ecLen);
    for (int i = 0; i < msg.length; i++) {
      final factor = msg[i] ^ rem[0];
      for (int k = 0; k < ecLen - 1; k++) {
        rem[k] = rem[k + 1];
      }
      rem[ecLen - 1] = 0;
      for (int j = 0; j < ecLen; j++) {
        rem[j] ^= _gfMul(gen[j + 1], factor);
      }
    }
    return rem;
  }

  static String buildQrSvg(String text) {
    final rawUtf8 = utf8.encode(text);
    final bytes = rawUtf8.length > 104 ? rawUtf8.sublist(0, 104) : rawUtf8;
    const n = 37;
    const dataCap = 108;
    const ecLen = 26;

    final bits = <int>[];
    void pushBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(0x4, 4);
    pushBits(bytes.length, 8);
    for (final b in bytes) {
      pushBits(b, 8);
    }
    for (int i = 0; i < 4 && bits.length < dataCap * 8; i++) {
      bits.add(0);
    }
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final dataBytes = Uint8List(dataCap);
    final byteCount = bits.length ~/ 8;
    for (int i = 0; i < byteCount; i++) {
      int v = 0;
      for (int b = 0; b < 8; b++) {
        v = (v << 1) | bits[i * 8 + b];
      }
      dataBytes[i] = v;
    }
    bool padToggle = true;
    for (int i = byteCount; i < dataCap; i++) {
      dataBytes[i] = padToggle ? 0xEC : 0x11;
      padToggle = !padToggle;
    }

    final ecBytes = _rsEncode(dataBytes, ecLen);
    final codewords = Uint8List(dataCap + ecLen)
      ..setRange(0, dataCap, dataBytes)
      ..setRange(dataCap, dataCap + ecLen, ecBytes);

    final grid = List.generate(n, (_) => Uint8List(n));
    final reserved = List.generate(n, (_) => Uint8List(n));

    void placeFinder(int r0, int c0) {
      for (int r = -1; r <= 7; r++) {
        for (int c = -1; c <= 7; c++) {
          final rr = r0 + r, cc = c0 + c;
          if (rr < 0 || rr >= n || cc < 0 || cc >= n) continue;
          final outer = (r >= 0 && r <= 6 && (c == 0 || c == 6)) || (c >= 0 && c <= 6 && (r == 0 || r == 6));
          final inner = (r >= 2 && r <= 4 && c >= 2 && c <= 4);
          grid[rr][cc] = (outer || inner) ? 1 : 0;
          reserved[rr][cc] = 1;
        }
      }
    }

    placeFinder(0, 0);
    placeFinder(0, n - 7);
    placeFinder(n - 7, 0);

    for (int r = -2; r <= 2; r++) {
      for (int c = -2; c <= 2; c++) {
        grid[30 + r][30 + c] = (r.abs() == 2 || c.abs() == 2 || (r == 0 && c == 0)) ? 1 : 0;
        reserved[30 + r][30 + c] = 1;
      }
    }

    for (int i = 8; i < n - 8; i++) {
      grid[6][i] = (i % 2 == 0) ? 1 : 0;
      reserved[6][i] = 1;
      grid[i][6] = (i % 2 == 0) ? 1 : 0;
      reserved[i][6] = 1;
    }

    for (int i = 0; i < 9; i++) {
      reserved[8][i] = 1;
      reserved[i][8] = 1;
    }
    for (int i = 0; i < 8; i++) {
      reserved[8][n - 1 - i] = 1;
      reserved[n - 1 - i][8] = 1;
    }
    grid[n - 8][8] = 1;
    reserved[n - 8][8] = 1;

    int bitIdx = 0;
    final totalBits = codewords.length * 8;
    bool upward = true;
    for (int col = n - 1; col >= 1; col -= 2) {
      if (col == 6) col--;
      for (int step = 0; step < n; step++) {
        final r = upward ? (n - 1 - step) : step;
        for (int dx = 0; dx < 2; dx++) {
          final c = col - dx;
          if (reserved[r][c] == 0) {
            int bit = 0;
            if (bitIdx < totalBits) {
              bit = (codewords[bitIdx >> 3] >> (7 - (bitIdx & 7))) & 1;
              bitIdx++;
            }
            if ((r + c) % 2 == 0) bit ^= 1;
            grid[r][c] = bit;
          }
        }
      }
      upward = !upward;
    }

    const fmt = 0x77C4;
    final fmtBits = List<int>.generate(15, (i) => (fmt >> (14 - i)) & 1);
    const f1 = [
      [8, 0], [8, 1], [8, 2], [8, 3], [8, 4], [8, 5], [8, 7], [8, 8],
      [7, 8], [5, 8], [4, 8], [3, 8], [2, 8], [1, 8], [0, 8]
    ];
    for (int i = 0; i < 15; i++) {
      grid[f1[i][0]][f1[i][1]] = fmtBits[i];
    }
    for (int i = 0; i < 7; i++) {
      grid[n - 1 - i][8] = fmtBits[i];
    }
    for (int i = 7; i < 15; i++) {
      grid[8][n - 15 + i] = fmtBits[i];
    }

    const quiet = 3;
    const full = n + quiet * 2;
    final sb = StringBuffer()
      ..write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $full $full" shape-rendering="crispEdges">')
      ..write('<rect width="$full" height="$full" rx="2" fill="#FFFFFF"/><g fill="#0B1320">');
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (grid[r][c] == 1) {
          sb.write('<rect x="${c + quiet}" y="${r + quiet}" width="1" height="1"/>');
        }
      }
    }
    sb.write('</g></svg>');
    return sb.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SvgPicture.string(buildQrSvg(data), width: size, height: size),
    );
  }
}
