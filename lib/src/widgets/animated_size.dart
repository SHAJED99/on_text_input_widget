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

// Flutter's `AnimatedSize`, but its intrinsic size is never smaller than the
// size it draws. While shrinking (e.g. an error line going away),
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

  // Growing: the child's size is the larger one. Shrinking: the size still
  // on screen is. Each animation tick lays out again, which clears the
  // cached intrinsics, so the answer follows the animation.
  // Saved after each layout: reading `size` in an intrinsic call would trip
  // a debug assert.
  Size _drawn = Size.zero;

  @override
  void performLayout() {
    super.performLayout();
    _drawn = size;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _drawn.height);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _drawn.height);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(super.computeMinIntrinsicWidth(height), _drawn.width);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(super.computeMaxIntrinsicWidth(height), _drawn.width);
}
