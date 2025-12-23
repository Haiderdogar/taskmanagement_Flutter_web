import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return ResponsiveBreakpoints.of(context).isMobile;
  }

  static bool isTablet(BuildContext context) {
    return ResponsiveBreakpoints.of(context).isTablet;
  }

  static bool isDesktop(BuildContext context) {
    return ResponsiveBreakpoints.of(context).isDesktop;
  }

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static EdgeInsets getScreenPadding(BuildContext context) {
    if (isDesktop(context)) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    }
  }

  static double getCardWidth(BuildContext context) {
    final screenWidth = getScreenWidth(context);

    if (isDesktop(context)) {
      // Desktop → allow multiple cards per row, constrain max width
      if (screenWidth > 1400) {
        return 400;
      } else if (screenWidth > 1000) {
        return 350;
      } else {
        return screenWidth * 0.45; // fallback for smaller laptops
      }
    } else if (isTablet(context)) {
      // Tablet → two cards per row max
      final cardWidth = screenWidth * 0.48;
      return cardWidth > 400 ? 400 : cardWidth; // clamp to avoid overflow
    } else {
      // Mobile → full width with safe padding
      return screenWidth - 32;
    }
  }

  static int getGridCrossAxisCount(BuildContext context) {
    if (isDesktop(context)) {
      return 4;
    } else if (isTablet(context)) {
      return 2;
    } else {
      return 1;
    }
  }

  static double getDialogWidth(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    if (isDesktop(context)) {
      return screenWidth * 0.4;
    } else if (isTablet(context)) {
      return screenWidth * 0.7;
    } else {
      return screenWidth * 0.9;
    }
  }
}
