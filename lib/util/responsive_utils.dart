import 'package:flutter/material.dart';

/// Responsive utility class for adaptive UI sizing across different screen sizes
class ResponsiveUtils {
  // Base width reference (iPhone SE/8)
  static const double _baseWidth = 375.0;

  /// Get the screen width
  static double getWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get the screen height
  static double getHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get responsive font size based on screen width
  ///
  /// [context] - BuildContext for accessing MediaQuery
  /// [size] - Base font size
  ///
  /// Returns scaled font size with min 0.8x and max 1.3x
  static double getFontSize(BuildContext context, double size) {
    double width = MediaQuery.of(context).size.width;
    double scaleFactor = width / _baseWidth;
    return size * scaleFactor.clamp(0.8, 1.3);
  }

  /// Get responsive icon size based on screen width
  ///
  /// [context] - BuildContext for accessing MediaQuery
  /// [size] - Base icon size
  ///
  /// Returns scaled icon size with min 0.8x and max 1.2x
  static double getIconSize(BuildContext context, double size) {
    double width = MediaQuery.of(context).size.width;
    double scaleFactor = width / _baseWidth;
    return size * scaleFactor.clamp(0.8, 1.2);
  }

  /// Get responsive padding/spacing based on screen width
  ///
  /// [context] - BuildContext for accessing MediaQuery
  /// [padding] - Base padding value
  ///
  /// Returns scaled padding with min 0.8x and max 1.2x
  static double getPadding(BuildContext context, double padding) {
    double width = MediaQuery.of(context).size.width;
    double scaleFactor = width / _baseWidth;
    return padding * scaleFactor.clamp(0.8, 1.2);
  }

  /// Get responsive spacing (alias for getPadding)
  static double getSpacing(BuildContext context, double spacing) {
    return getPadding(context, spacing);
  }

  /// Check if device is mobile (width < 600)
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  /// Check if device is tablet (width >= 600 and < 1024)
  static bool isTablet(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1024;
  }

  /// Check if device is desktop (width >= 1024)
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  /// Get responsive value based on device type
  ///
  /// Returns [mobile] value for mobile devices,
  /// [tablet] value for tablets (or mobile if tablet not provided),
  /// [desktop] value for desktop (or tablet/mobile if desktop not provided)
  static T getResponsiveValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context) && desktop != null) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }
}
