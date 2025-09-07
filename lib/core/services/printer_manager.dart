import 'package:flutter/material.dart';

class PrinterManager {
  static const double _defaultPrinterWidth = 80.0; // Default 80mm printer width
  static const double _thermalPrinterWidth = 58.0; // 58mm thermal printer width
  static const double _widePrinterWidth = 112.0; // 112mm wide printer width
  
  /// Get the current printer width in mm
  static double getPrinterWidth(BuildContext context) {
    // You can implement actual printer detection logic here
    // For now, we'll use a default width that can be configured
    return _defaultPrinterWidth;
  }
  
  /// Get the printer width in logical pixels
  static double getPrinterWidthInPixels(BuildContext context) {
    double printerWidthMm = getPrinterWidth(context);
    // Convert mm to pixels (approximate conversion)
    // 1 inch = 25.4 mm, and we'll use device pixel ratio
    double devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    double printerWidthInches = printerWidthMm / 25.4;
    double printerWidthPixels = printerWidthInches * 96 * devicePixelRatio; // 96 DPI base
    
    return printerWidthPixels;
  }
  
  /// Check if the current layout should be horizontal based on printer width
  static bool shouldUseHorizontalLayout(BuildContext context) {
    double printerWidth = getPrinterWidth(context);
    // Use horizontal layout for wider printers (e.g., 80mm+)
    return printerWidth >= 80.0;
  }
  
  /// Get optimal font size based on printer width
  static double getOptimalFontSize(BuildContext context, {double baseSize = 14.0}) {
    double printerWidth = getPrinterWidth(context);
    
    if (printerWidth <= 58.0) {
      return baseSize * 0.8; // Smaller font for narrow printers
    } else if (printerWidth <= 80.0) {
      return baseSize; // Standard font for 80mm printers
    } else {
      return baseSize * 1.2; // Larger font for wide printers
    }
  }
  
  /// Get optimal spacing based on printer width
  static double getOptimalSpacing(BuildContext context, {double baseSpacing = 8.0}) {
    double printerWidth = getPrinterWidth(context);
    
    if (printerWidth <= 58.0) {
      return baseSpacing * 0.6; // Tighter spacing for narrow printers
    } else if (printerWidth <= 80.0) {
      return baseSpacing; // Standard spacing for 80mm printers
    } else {
      return baseSpacing * 1.4; // Wider spacing for wide printers
    }
  }
  
  /// Configure printer width (can be called from settings or printer detection)
  static void configurePrinterWidth(double widthMm) {
    // This method can be used to set the printer width dynamically
    // You might want to store this in shared preferences or a configuration file
  }
  
  /// Get printer type based on width
  static String getPrinterType(BuildContext context) {
    double printerWidth = getPrinterWidth(context);
    
    if (printerWidth <= 58.0) {
      return 'Thermal (58mm)';
    } else if (printerWidth <= 80.0) {
      return 'Standard (80mm)';
    } else {
      return 'Wide (112mm+)';
    }
  }
}



