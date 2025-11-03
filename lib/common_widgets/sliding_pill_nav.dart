import 'package:flutter/material.dart';
import 'dart:ui' show lerpDouble;

class SlidingPillNav extends StatefulWidget {
  const SlidingPillNav({
    super.key,
    required this.labels,
    this.initialIndex = 0,
    this.onChanged,
    this.height = 44,
    this.itemHPadding = 16,
    this.gap = 4,
    this.duration = const Duration(milliseconds: 320),
    this.curve = Curves.easeInOut,
    this.textStyle,
    this.radius = 999,
    this.outerPadding = const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
    this.borderWidth = 1.4,
    this.neumorphic = true,
    this.pillElevation = 18.0,
    this.pillShadowOpacity,
    this.contentInset = const EdgeInsets.all(3),
    this.onWillChange,
  });

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int>? onChanged;
  final Future<bool> Function(int from, int to)? onWillChange;
  final double height;
  final double itemHPadding;
  final double gap;
  final Duration duration;
  final Curve curve;
  final TextStyle? textStyle;
  final double radius;
  final EdgeInsets outerPadding;

  final double borderWidth;
  final bool neumorphic;
  final double pillElevation;
  final double? pillShadowOpacity;

  /// Khoảng lọt lòng giữa viền và nội dung (pill + text)
  final EdgeInsets contentInset;

  @override
  State<SlidingPillNav> createState() => _SlidingPillNavState();
}

class _SlidingPillNavState extends State<SlidingPillNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  late CurvedAnimation _anim;

  late int _selected;
  int? _hoverIndex;
  List<double> _itemW = const [];
  List<double> _offsetX = const [];

  double _fromL = 0, _fromW = 0, _toL = 0, _toW = 0;
  bool _ready = false;
  int? _indexAtDx(double dx) {
    for (int i = 0; i < _itemW.length; i++) {
      final l = _offsetX[i], r = l + _itemW[i];
      if (dx >= l && dx <= r) return i;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _selected = widget.initialIndex.clamp(0, widget.labels.length - 1);
    _ctl = AnimationController(vsync: this, duration: widget.duration);
    _anim = CurvedAnimation(parent: _ctl, curve: widget.curve)
      ..addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _recomputeMetrics();
  }

  void _recomputeMetrics() {
    final base =
        (widget.textStyle ?? Theme.of(context).textTheme.labelLarge) ??
        const TextStyle(fontSize: 16);

    _itemW = widget.labels.map((s) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: base),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      return tp.size.width + widget.itemHPadding * 2;
    }).toList();

    _offsetX = List.filled(_itemW.length, 0);
    double x =
        widget.outerPadding.left + widget.contentInset.left; // <<< inset trái
    for (int i = 0; i < _itemW.length; i++) {
      if (i > 0) x += widget.gap;
      _offsetX[i] = x;
      x += _itemW[i];
    }

    _fromL = _toL = _offsetX[_selected];
    _fromW = _toW = _itemW[_selected];
    _ready = true;
    setState(() {});
  }

  void _animateTo(int i) {
    _fromL = lerpDouble(_fromL, _toL, _anim.value) ?? _toL;
    _fromW = lerpDouble(_fromW, _toW, _anim.value) ?? _toW;
    _toL = _offsetX[i];
    _toW = _itemW[i];
    _ctl
      ..duration = widget.duration
      ..forward(from: 0);
  }

  Future<void> _hitTestTap(Offset p) async {
    for (int i = 0; i < _itemW.length; i++) {
      final l = _offsetX[i], r = l + _itemW[i];
      if (p.dx >= l && p.dx <= r) {
        if (i == _selected) return;

        // chặn trước khi đổi (nếu có)
        if (widget.onWillChange != null) {
          final ok = await widget.onWillChange!(_selected, i);
          if (!mounted || !ok) return;
        }

        _selected = i;
        _animateTo(i);
        widget.onChanged?.call(i);
        break;
      }
    }
  }

  @override
  void didUpdateWidget(covariant SlidingPillNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.labels != widget.labels ||
        oldWidget.itemHPadding != widget.itemHPadding ||
        oldWidget.gap != widget.gap ||
        oldWidget.textStyle != widget.textStyle ||
        oldWidget.radius != widget.radius ||
        oldWidget.duration != widget.duration ||
        oldWidget.curve != widget.curve ||
        oldWidget.outerPadding != widget.outerPadding ||
        oldWidget.borderWidth != widget.borderWidth ||
        oldWidget.pillElevation != widget.pillElevation ||
        oldWidget.pillShadowOpacity != widget.pillShadowOpacity ||
        oldWidget.neumorphic != widget.neumorphic ||
        oldWidget.contentInset != widget.contentInset) {
      _recomputeMetrics();
      _anim = CurvedAnimation(parent: _ctl, curve: widget.curve)
        ..addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return SizedBox(height: widget.height);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bg = isDark ? (cs.surfaceContainerHigh) : cs.surface;
    final border = isDark
        ? cs.outlineVariant.withValues(alpha: 0.7)
        : cs.outline;
    final pill = isDark ? cs.primaryContainer : cs.primary;

    final textSel = isDark
        ? Colors.white.withValues(alpha: 0.97)
        : cs.onPrimary;
    final textUnsel = isDark
        ? cs.onSurface.withValues(alpha: 0.60)
        : cs.onSurfaceVariant.withValues(alpha: 0.78);

    final t = _anim.value;
    final pillLeft = lerpDouble(_fromL, _toL, t)!;
    final pillWidth = lerpDouble(_fromW, _toW, t)!;

    // tổng width = padding trái + content + padding phải (có cả contentInset hai phía)
    final totalWidth =
        _offsetX.last +
        _itemW.last +
        widget.outerPadding.right +
        widget.contentInset.right;

    final base =
        (widget.textStyle ?? theme.textTheme.labelLarge) ??
        const TextStyle(fontSize: 16);

    // pill nằm “lọt lòng” theo contentInset
    final pillRect = Rect.fromLTWH(
      pillLeft,
      widget.contentInset.top,
      pillWidth,
      widget.height - widget.contentInset.vertical,
    );

    final rr = Radius.circular(widget.radius);
    final track = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, totalWidth, widget.height),
      topLeft: rr,
      topRight: rr,
      bottomLeft: rr,
      bottomRight: rr,
    );

    final shadowOpacity = widget.pillShadowOpacity ?? (isDark ? 0.55 : 0.20);
    final shadowColor = Colors.black.withValues(alpha: shadowOpacity);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (e) {
        final i = _indexAtDx(e.localPosition.dx);
        if (i != _hoverIndex) setState(() => _hoverIndex = i);
      },
      onExit: (_) => setState(() => _hoverIndex = null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _hitTestTap(d.localPosition),
        child: CustomPaint(
          size: Size(totalWidth, widget.height),
          painter: _NeumoPillPainter(
            track: track,
            bg: bg,
            border: border,
            borderWidth: widget.borderWidth,
            pill: pill,
            pillRect: pillRect,
            labels: widget.labels,
            offsets: _offsetX,
            widths: _itemW,
            // đẩy toàn bộ text xuống/lên theo contentInset để không chạm viền
            textVerticalInset: widget.contentInset.top,
            padLeft: widget.outerPadding.left + widget.contentInset.left,
            gap: widget.gap,
            textBase: base.copyWith(fontWeight: FontWeight.w600),
            textUnsel: textUnsel,
            textSel: textSel,
            neumorphic: widget.neumorphic,
            pillShadowColor: shadowColor,
            pillElevation: widget.pillElevation,
            addBorderHighlight: isDark,
            contentHeight: widget.height - widget.contentInset.vertical,
            hoverIndex: _hoverIndex,
            hoverOverlayOpacity: 0.12,
          ),
        ),
      ),
    );
  }
}

class _NeumoPillPainter extends CustomPainter {
  _NeumoPillPainter({
    required this.track,
    required this.bg,
    required this.border,
    required this.borderWidth,
    required this.pill,
    required this.pillRect,
    required this.labels,
    required this.offsets,
    required this.widths,
    required this.textVerticalInset,
    required this.padLeft,
    required this.gap,
    required this.textBase,
    required this.textUnsel,
    required this.textSel,
    required this.neumorphic,
    required this.pillShadowColor,
    required this.pillElevation,
    required this.addBorderHighlight,
    required this.contentHeight,
    required this.hoverIndex,
    required this.hoverOverlayOpacity,
  });

  final RRect track;
  final Color bg, border, pill, textUnsel, textSel;
  final double borderWidth;

  final Rect pillRect;
  final List<String> labels;
  final List<double> offsets, widths;
  final double textVerticalInset;
  final double padLeft;
  final double gap;
  final TextStyle textBase;

  final bool neumorphic;
  final Color pillShadowColor;
  final double pillElevation;
  final bool addBorderHighlight;

  final double contentHeight;
  final int? hoverIndex;
  final double hoverOverlayOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    // track background
    final bgPaint = Paint()..color = bg;
    canvas.drawRRect(track, bgPaint);

    // soft outer shadow
    if (neumorphic) {
      final trackPath = Path()..addRRect(track);
      canvas.save();
      canvas.translate(0, 1.5);
      canvas.drawShadow(
        trackPath,
        Colors.black.withValues(alpha: 0.15),
        6,
        false,
      );
      canvas.restore();
    }

    // track border
    final borderPaint = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawRRect(track, borderPaint);
    if (addBorderHighlight) {
      final hi = Paint()
        ..color = Colors.white.withValues(alpha: 0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawRRect(track, hi);
    }

    // pill shadow
    final pillRRect = RRect.fromRectAndRadius(
      pillRect,
      Radius.circular(track.blRadiusX),
    );
    if (neumorphic) {
      final path = Path()..addRRect(pillRRect);
      canvas.save();
      canvas.translate(0, 2.0);
      canvas.drawShadow(path, pillShadowColor, pillElevation, false);
      canvas.restore();
    }

    // pill body
    final pillPaint = Paint()..color = pill;
    canvas.drawRRect(pillRRect, pillPaint);

    // split clip
    final whole = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final inPill = Path()..addRRect(pillRRect);
    final outPill = Path.combine(PathOperation.difference, whole, inPill);
    // ADD: overlay hover rất nhẹ, chỉ phần ngoài pill
    if (hoverIndex != null) {
      final i = hoverIndex!;
      if (i >= 0 && i < offsets.length) {
        final l = offsets[i], w = widths[i];
        final itemRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(l, pillRect.top, w, pillRect.height),
          Radius.circular(track.blRadiusX),
        );
        final itemPath = Path()..addRRect(itemRRect);
        final hoverOutside = Path.combine(
          PathOperation.intersect,
          itemPath,
          outPill,
        );
        final hoverPaint = Paint()
          ..color = textUnsel.withValues(alpha: hoverOverlayOpacity);
        canvas.drawPath(hoverOutside, hoverPaint);
      }
    }

    for (int i = 0; i < labels.length; i++) {
      final l = offsets[i], w = widths[i];
      final text = labels[i];

      final tp = TextPainter(
        text: TextSpan(text: text, style: textBase),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final dx = l + (w - tp.width) / 2;
      final dy = textVerticalInset + (contentHeight - tp.height) / 2;

      // outside
      canvas.save();
      canvas.clipPath(outPill);
      TextPainter(
          text: TextSpan(
            text: text,
            style: textBase.copyWith(color: textUnsel),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )
        ..layout()
        ..paint(canvas, Offset(dx, dy));
      canvas.restore();

      // inside
      canvas.save();
      canvas.clipPath(inPill);
      TextPainter(
          text: TextSpan(
            text: text,
            style: textBase.copyWith(color: textSel),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )
        ..layout()
        ..paint(canvas, Offset(dx, dy));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _NeumoPillPainter old) {
    return track != old.track ||
        bg != old.bg ||
        border != old.border ||
        borderWidth != old.borderWidth ||
        pill != old.pill ||
        pillRect != old.pillRect ||
        labels != old.labels ||
        offsets != old.offsets ||
        widths != old.widths ||
        textBase != old.textBase ||
        textUnsel != old.textUnsel ||
        textSel != old.textSel ||
        neumorphic != old.neumorphic ||
        pillShadowColor != old.pillShadowColor ||
        pillElevation != old.pillElevation ||
        contentHeight != old.contentHeight ||
        textVerticalInset != old.textVerticalInset ||
        hoverIndex != old.hoverIndex ||
        hoverOverlayOpacity != old.hoverOverlayOpacity;
  }
}
