import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps any widget with a subtle 0.98 scale press animation.
/// Use this instead of raw GestureDetector for all interactive cards.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool haptic;
  final Duration duration;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.haptic = false,
    this.duration = const Duration(milliseconds: 100),
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _onTapDown(TapDownDetails _) => setState(() => _pressed = true);
  void _onTapUp(TapUpDetails _)     => setState(() => _pressed = false);
  void _onTapCancel()               => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      if (widget.haptic) HapticFeedback.lightImpact();
      widget.onTap?.call();
    },
    onLongPress: widget.onLongPress,
    onTapDown: _onTapDown,
    onTapUp: _onTapUp,
    onTapCancel: _onTapCancel,
    child: AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: widget.duration,
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Standardised drag handle for all bottom sheets.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 28, height: 3,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: dark ? Colors.white24 : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}

/// Shows a modal bottom sheet with haptic feedback and rounded corners.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext) builder,
  bool isScrollControlled = false,
  double? heightFactor,
}) {
  HapticFeedback.lightImpact();
  final dark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: dark ? const Color(0xFF1A1620) : Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: heightFactor != null
        ? (ctx) => SizedBox(
              height: MediaQuery.of(ctx).size.height * heightFactor,
              child: builder(ctx))
        : builder,
  );
}

/// Shimmer loading placeholder for cards.
class ShimmerCard extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;
  const ShimmerCard({
    super.key,
    this.height = 80,
    this.width,
    this.radius = 12,
  });

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _anim = Tween<double>(begin: -2, end: 2).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base  = dark ? const Color(0xFF1A1620) : const Color(0xFFE8E4DF);
    final shine = dark ? const Color(0xFF232030) : const Color(0xFFF5F1EB);

    return AnimatedBuilder(
      animation: _anim,
      builder: (ctx, child) => Container(
        height: widget.height,
        width: widget.width ?? double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(_anim.value - 1, 0),
            end: Alignment(_anim.value + 1, 0),
            colors: [base, shine, base],
          ),
        ),
      ),
    );
  }
}
