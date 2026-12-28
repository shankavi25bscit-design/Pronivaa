import 'package:flutter/material.dart';

/// Responsive layout breakpoints aligned with mobile, tablet, and desktop widths.
class ResponsiveBreakpoints {
  const ResponsiveBreakpoints._();

  static const double tablet = 600;
  static const double rail = 840;
  static const double desktop = 1200;

  static bool isMobile(double width) => width < tablet;
  static bool isTablet(double width) => width >= tablet && width < desktop;
  static bool isDesktop(double width) => width >= desktop;
  static bool useNavigationRail(double width) => width >= rail;
}

/// Centers page content with a comfortable reading width on tablet and desktop.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({
    super.key,
    required this.child,
    this.maxWidth = 1040,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
