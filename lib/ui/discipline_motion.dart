import 'package:flutter/material.dart';

/// Animates only presentation, preserving child elements and their state.
class DisciplineReveal extends StatelessWidget {
  final bool visible;
  final Widget child;
  const DisciplineReveal({super.key, this.visible = true, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: visible ? 1 : 0),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, content) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, reduceMotion ? 0 : (1 - value) * 9),
          child: content,
        ),
      ),
    );
  }
}

class DisciplinePageTransitions extends PageTransitionsBuilder {
  const DisciplinePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: eased.drive(Tween<Offset>(begin: const Offset(0, .025), end: Offset.zero)),
        child: child,
      ),
    );
  }
}

/// Animates the visual fill only. The supplied data value is never modified.
class DisciplineProgress extends StatelessWidget {
  final double value;
  final double minHeight;
  final Color backgroundColor;
  final Color color;
  const DisciplineProgress({super.key, required this.value, required this.minHeight,
    required this.backgroundColor, required this.color});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? value : 0.0, end: value),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) => LinearProgressIndicator(
        value: animatedValue, minHeight: minHeight,
        backgroundColor: backgroundColor, color: color,
        semanticsValue: '${(value * 100).round()}%',
      ),
    );
  }
}
