# Printer Manager & Voucher Printing Screen

This module provides a flexible and adaptive printing solution for different printer widths and layouts.

## Features

- **Dynamic Width Support**: Automatically adapts to different printer widths (58mm, 80mm, 112mm)
- **Adaptive Layout**: Switches between horizontal and vertical layouts based on printer width
- **Responsive Design**: Font sizes and spacing automatically adjust to printer specifications
- **Easy Configuration**: Simple settings dialog to configure printer parameters
- **Arabic RTL Support**: Full support for Arabic text and right-to-left layout

## Components

### 1. PrinterManager (`lib/core/services/printer_manager.dart`)

A utility class that manages printer configurations and provides helper methods for:
- Printer width detection
- Layout optimization
- Font size calculation
- Spacing optimization

#### Key Methods:

```dart
// Get current printer width in mm
double getPrinterWidth(BuildContext context)

// Get printer width in pixels
double getPrinterWidthInPixels(BuildContext context)

// Check if horizontal layout should be used
bool shouldUseHorizontalLayout(BuildContext context)

// Get optimal font size for current printer
double getOptimalFontSize(BuildContext context, {double baseSize = 14.0})

// Get optimal spacing for current printer
double getOptimalSpacing(BuildContext context, {double baseSpacing = 8.0})

// Configure printer width dynamically
void configurePrinterWidth(double widthMm)
```

### 2. VoucherPrintingScreen (`lib/patient/payment/presentation/view/screens/voucher_printing_screen.dart`)

A complete screen for printing vouchers with:
- Printer information display
- Voucher preview with adaptive layout
- Settings configuration
- Print functionality

#### Usage:

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => VoucherPrintingScreen(
      voucherData: {
        'invoiceNumber': 'INV-2024-001',
        'date': '2024-01-15',
        'patientName': 'أحمد محمد علي',
        'phone': '+20 123 456 789',
        'doctorName': 'د. سارة أحمد',
        'specialty': 'طب القلب',
        'appointmentTime': '2024-01-15 14:30',
        'appointmentType': 'استشارة عادية',
        'price': '150.00',
      },
    ),
  ),
);
```

## Supported Printer Widths

| Width | Type | Layout | Description |
|-------|------|--------|-------------|
| 58mm | Thermal | Vertical | Compact layout for narrow printers |
| 80mm | Standard | Horizontal | Balanced layout for standard printers |
| 112mm+ | Wide | Horizontal | Spacious layout for wide printers |

## Layout Adaptation

### Horizontal Layout (80mm+)
- Information displayed in rows with two columns
- Better use of horizontal space
- Suitable for wider printers

### Vertical Layout (58mm)
- Information displayed in single column
- Optimized for narrow thermal printers
- Compact and efficient

## Customization

### Adding New Printer Widths

1. Update the constants in `PrinterManager`:
```dart
static const double _customPrinterWidth = 100.0;
```

2. Update the `shouldUseHorizontalLayout` method:
```dart
static bool shouldUseHorizontalLayout(BuildContext context) {
  double printerWidth = getPrinterWidth(context);
  return printerWidth >= 80.0; // Adjust threshold as needed
}
```

### Customizing Layout Logic

Modify the `_buildVoucherContent()` method in `VoucherPrintingScreen` to add custom layout conditions:

```dart
Widget _buildVoucherContent() {
  double printerWidth = PrinterManager.getPrinterWidth(context);
  
  if (printerWidth >= 100.0) {
    return _buildWideLayout();
  } else if (printerWidth >= 80.0) {
    return _buildHorizontalLayout();
  } else {
    return _buildVerticalLayout();
  }
}
```

## Integration with Existing Code

### 1. Import the required files:

```dart
import 'package:consult_me/core/services/printer_manager.dart';
import 'package:consult_me/patient/payment/presentation/view/screens/voucher_printing_screen.dart';
```

### 2. Use in your existing screens:

```dart
// Example: Add print button to payment confirmation
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VoucherPrintingScreen(
          voucherData: paymentData,
        ),
      ),
    );
  },
  child: Text('طباعة الفاتورة'),
)
```

## Future Enhancements

- **Bluetooth Printer Support**: Integration with ESC/POS printers
- **PDF Generation**: Export vouchers as PDF files
- **Print Preview**: Enhanced preview with zoom and rotation
- **Template System**: Customizable voucher templates
- **Batch Printing**: Print multiple vouchers at once

## Dependencies

Make sure you have these packages in your `pubspec.yaml`:

```yaml
dependencies:
  flutter_screenutil: ^latest_version
  # Add printer-specific packages as needed:
  # esc_pos_utils: ^latest_version
  # esc_pos_bluetooth: ^latest_version
```

## Notes

- The current implementation includes a simulated printing process
- For actual printing, integrate with ESC/POS or other printing libraries
- Test the layout on different screen sizes to ensure proper display
- Consider adding printer detection for automatic width configuration



