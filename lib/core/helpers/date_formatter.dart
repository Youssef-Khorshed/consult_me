import 'package:flutter/services.dart';

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Keep only digits and limit to 8 (ddMMyyyy)
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) digits = digits.substring(0, 8);

    // Split into parts based on what user has typed
    final dayLen = digits.length >= 2 ? 2 : digits.length;
    final monthLen = digits.length > 2 ? (digits.length >= 4 ? 2 : digits.length - 2) : 0;
    final yearLen = digits.length > 4 ? digits.length - 4 : 0; // up to 4

    String dayRaw = dayLen > 0 ? digits.substring(0, dayLen) : '';
    String monthRaw = monthLen > 0 ? digits.substring(2, 2 + monthLen) : '';
    String yearRaw = yearLen > 0 ? digits.substring(4, 4 + yearLen) : '';

    // Correct month if fully provided (2 digits)
    String monthCorrected;
    if (monthLen == 2) {
      var m = int.tryParse(monthRaw) ?? 0;
      if (m < 1) m = 1;
      if (m > 12) m = 12;
      monthCorrected = m.toString().padLeft(2, '0');
    } else {
      monthCorrected = monthRaw; // allow partial month input
    }

    // Determine year, and cap to current year if fully provided
    final nowYear = DateTime.now().year;
    String yearCorrected;
    if (yearLen == 4) {
      var y = int.tryParse(yearRaw) ?? nowYear;
      if (y > nowYear) y = nowYear;
      yearCorrected = y.toString();
    } else {
      yearCorrected = yearRaw; // keep partial
    }

    // Compute max valid day based on month and year (use sensible defaults for partial input)
    int monthForCalc;
    if (monthLen == 2) {
      monthForCalc = int.tryParse(monthCorrected) ?? 1;
    } else if (monthLen == 1) {
      // For single digit month, assume that digit (1..9). If 0 typed, treat as 1
      monthForCalc = int.tryParse(monthRaw) ?? 1;
      if (monthForCalc < 1) monthForCalc = 1;
      if (monthForCalc > 12) monthForCalc = 12;
    } else {
      monthForCalc = 1;
    }

    int yearForCalc;
    if (yearLen == 4) {
      yearForCalc = int.tryParse(yearCorrected) ?? nowYear;
    } else {
      // Use a leap year to allow typing 29-02 while entering the year
      yearForCalc = 2000;
    }

    int maxDay = _daysInMonth(yearForCalc, monthForCalc);

    // Correct day if fully provided (2 digits)
    String dayCorrected;
    if (dayLen == 2) {
      var d = int.tryParse(dayRaw) ?? 1;
      if (d < 1) d = 1;
      if (d > maxDay) d = maxDay;
      dayCorrected = d.toString().padLeft(2, '0');
    } else {
      dayCorrected = dayRaw; // allow partial
    }

    // Re-assemble formatted text dd-MM-yyyy (only include separators when next part starts)
    final buffer = StringBuffer();
    buffer.write(dayCorrected);
    if (digits.length > 2) buffer.write('-');
    buffer.write(monthCorrected);
    if (digits.length > 4) buffer.write('-');
    buffer.write(yearCorrected);

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  bool _isLeapYear(int year) {
    if (year % 400 == 0) return true;
    if (year % 100 == 0) return false;
    return year % 4 == 0;
  }

  int _daysInMonth(int year, int month) {
    const monthDays = <int>[31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (month == 2 && _isLeapYear(year)) return 29;
    return monthDays[(month - 1).clamp(0, 11)];
  }
}
