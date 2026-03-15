import 'package:flutter/material.dart';

class Responsive {
  static const double mobileBreakpoint = 768;
  static const double tabletBreakpoint = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= mobileBreakpoint && w < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  static int gridColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  static double horizontalPadding(BuildContext context) {
    if (isMobile(context)) return 20;
    if (isTablet(context)) return 40;
    return 80;
  }

  static double heroFontSize(BuildContext context) {
    if (isMobile(context)) return 36;
    if (isTablet(context)) return 52;
    return 72;
  }

  static double sectionTitleSize(BuildContext context) {
    if (isMobile(context)) return 28;
    if (isTablet(context)) return 36;
    return 48;
  }
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext, bool isMobile, bool isTablet) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return builder(
          context,
          Responsive.isMobile(context),
          Responsive.isTablet(context),
        );
      },
    );
  }
}
