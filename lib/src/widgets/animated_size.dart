part of '../../on_text_input_widget.dart';

class _CustomAnimatedSize extends StatelessWidget {
  const _CustomAnimatedSize({
    this.child,
    required this.alignment,
    required this.duration,
    required this.curve,
    required this.clipBehavior,
    this.widthFactor,
  });
  final Widget? child;
  final AlignmentGeometry alignment;
  final Duration duration;
  final Curve curve;
  final Clip clipBehavior;
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: _AnimatedSize(
        curve: curve,
        clipBehavior: clipBehavior,
        alignment: alignment,
        duration: duration,
        child: child ?? const SizedBox(),
      ),
    );
  }
}

// Flutter's `AnimatedSize`, but its intrinsic height is never smaller than
// the height it draws. While shrinking (e.g. an error line going away),
// `AnimatedSize` reports the child's final, smaller size, so an
// `IntrinsicHeight` above it gives too little room and a `Column` overflows
// until the animation ends.
class _AnimatedSize extends StatefulWidget {
  const _AnimatedSize({
    required this.child,
    required this.alignment,
    required this.duration,
    required this.curve,
    required this.clipBehavior,
  });

  final Widget child;
  final AlignmentGeometry alignment;
  final Duration duration;
  final Curve curve;
  final Clip clipBehavior;

  @override
  State<_AnimatedSize> createState() => _AnimatedSizeState();
}

class _AnimatedSizeState extends State<_AnimatedSize>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return _AnimatedSizeBox(
      alignment: widget.alignment,
      duration: widget.duration,
      curve: widget.curve,
      clipBehavior: widget.clipBehavior,
      vsync: this,
      child: widget.child,
    );
  }
}

class _AnimatedSizeBox extends SingleChildRenderObjectWidget {
  const _AnimatedSizeBox({
    required super.child,
    required this.alignment,
    required this.duration,
    required this.curve,
    required this.clipBehavior,
    required this.vsync,
  });

  final AlignmentGeometry alignment;
  final Duration duration;
  final Curve curve;
  final Clip clipBehavior;
  final TickerProvider vsync;

  @override
  RenderAnimatedSize createRenderObject(BuildContext context) {
    return _RenderAnimatedSize(
      alignment: alignment,
      duration: duration,
      curve: curve,
      vsync: vsync,
      textDirection: Directionality.maybeOf(context),
      clipBehavior: clipBehavior,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderAnimatedSize renderObject,
  ) {
    renderObject
      ..alignment = alignment
      ..duration = duration
      ..curve = curve
      ..vsync = vsync
      ..textDirection = Directionality.maybeOf(context)
      ..clipBehavior = clipBehavior;
  }
}

class _RenderAnimatedSize extends RenderAnimatedSize {
  _RenderAnimatedSize({
    required super.vsync,
    required super.duration,
    super.curve,
    super.alignment,
    super.textDirection,
    super.clipBehavior,
  });

  // Height drawn and width laid out at the last layout. Saved there:
  // reading `size` in an intrinsic call would trip a debug assert.
  double _drawnHeight = 0;
  double? _layoutWidth;

  @override
  void performLayout() {
    super.performLayout();
    _drawnHeight = size.height;
    _layoutWidth = constraints.maxWidth;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _atLeastDrawn(width, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _atLeastDrawn(width, super.computeMaxIntrinsicHeight(width));

  // Height only; widths stay Flutter's. The drawn height counts while
  // animating, and at the same width as the last layout, which covers the
  // frame a change starts on (asked before that layout starts the
  // animation). A new width (rotation, resize) gets Flutter's answer, so a
  // stale height never sticks. Growing: the child's height is the larger
  // one anyway. Each tick lays out again, clearing the cached intrinsics.
  double _atLeastDrawn(double width, double height) =>
      isAnimating || width == _layoutWidth
          ? math.max(height, _drawnHeight)
          : height;
}
