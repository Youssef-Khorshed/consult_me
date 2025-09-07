import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:consult_me/core/services/printer_manager.dart';
import 'package:consult_me/core/constants/app_colors.dart';

class VoucherPrintingScreen extends StatefulWidget {
  final Map<String, dynamic> voucherData;

  const VoucherPrintingScreen({
    Key? key,
    required this.voucherData,
  }) : super(key: key);

  @override
  State<VoucherPrintingScreen> createState() => _VoucherPrintingScreenState();
}

class _VoucherPrintingScreenState extends State<VoucherPrintingScreen> {
  double _printerWidth = 80.0; // Default printer width in mm
  bool _isHorizontalLayout = true;

  @override
  void initState() {
    super.initState();
    _updateLayoutSettings();
  }

  void _updateLayoutSettings() {
    setState(() {
      _printerWidth = PrinterManager.getPrinterWidth(context);
      _isHorizontalLayout = PrinterManager.shouldUseHorizontalLayout(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'طباعة الفاتورة',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 18.0),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showPrinterSettings,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(PrinterManager.getOptimalSpacing(context)),
            child: Column(
              children: [
                _buildPrinterInfoCard(),
                SizedBox(height: PrinterManager.getOptimalSpacing(context)),
                _buildVoucherPreview(),
                SizedBox(height: PrinterManager.getOptimalSpacing(context)),
                _buildPrintButton(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPrinterInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(PrinterManager.getOptimalSpacing(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معلومات الطابعة',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 16.0),
                fontWeight: FontWeight.bold,
                color: AppColors.mainColor,
              ),
            ),
            SizedBox(height: PrinterManager.getOptimalSpacing(context)),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'عرض الطابعة',
                    '$_printerWidth مم',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'نوع التخطيط',
                    _isHorizontalLayout ? 'أفقي' : 'عمودي',
                  ),
                ),
              ],
            ),
            SizedBox(height: PrinterManager.getOptimalSpacing(context)),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'نوع الطابعة',
                    PrinterManager.getPrinterType(context),
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'حجم الخط',
                    '${PrinterManager.getOptimalFontSize(context, baseSize: 14.0).toStringAsFixed(1)}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildVoucherPreview() {
    return Card(
      elevation: 2,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxWidth: PrinterManager.getPrinterWidthInPixels(context),
        ),
        padding: EdgeInsets.all(PrinterManager.getOptimalSpacing(context)),
        child: Column(
          children: [
            Text(
              'معاينة الفاتورة',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 16.0),
                fontWeight: FontWeight.bold,
                color: AppColors.mainColor,
              ),
            ),
            SizedBox(height: PrinterManager.getOptimalSpacing(context)),
            _buildVoucherContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherContent() {
    if (_isHorizontalLayout) {
      return _buildHorizontalLayout();
    } else {
      return _buildVerticalLayout();
    }
  }

  Widget _buildHorizontalLayout() {
    return Column(
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'فاتورة رقم: ${widget.voucherData['invoiceNumber'] ?? 'N/A'}',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'التاريخ: ${widget.voucherData['date'] ?? 'N/A'}',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
              ),
            ),
          ],
        ),
        Divider(height: PrinterManager.getOptimalSpacing(context)),
        
        // Patient Info
        Row(
          children: [
            Expanded(
              child: Text(
                'المريض: ${widget.voucherData['patientName'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'رقم الهاتف: ${widget.voucherData['phone'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
          ],
        ),
        
        SizedBox(height: PrinterManager.getOptimalSpacing(context)),
        
        // Doctor Info
        Row(
          children: [
            Expanded(
              child: Text(
                'الطبيب: ${widget.voucherData['doctorName'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'التخصص: ${widget.voucherData['specialty'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
          ],
        ),
        
        SizedBox(height: PrinterManager.getOptimalSpacing(context)),
        
        // Appointment Details
        Row(
          children: [
            Expanded(
              child: Text(
                'الموعد: ${widget.voucherData['appointmentTime'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'النوع: ${widget.voucherData['appointmentType'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
                ),
              ),
            ),
          ],
        ),
        
        Divider(height: PrinterManager.getOptimalSpacing(context)),
        
        // Price
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'السعر:',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.voucherData['price'] ?? '0'} جنيه',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
                fontWeight: FontWeight.bold,
                color: AppColors.mainColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVerticalLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'فاتورة رقم: ${widget.voucherData['invoiceNumber'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'التاريخ: ${widget.voucherData['date'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        
        Divider(height: PrinterManager.getOptimalSpacing(context)),
        
        // Patient Info
        Text(
          'المريض: ${widget.voucherData['patientName'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        Text(
          'رقم الهاتف: ${widget.voucherData['phone'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        
        SizedBox(height: PrinterManager.getOptimalSpacing(context)),
        
        // Doctor Info
        Text(
          'الطبيب: ${widget.voucherData['doctorName'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        Text(
          'التخصص: ${widget.voucherData['specialty'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        
        SizedBox(height: PrinterManager.getOptimalSpacing(context)),
        
        // Appointment Details
        Text(
          'الموعد: ${widget.voucherData['appointmentTime'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        Text(
          'النوع: ${widget.voucherData['appointmentType'] ?? 'N/A'}',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 12.0),
          ),
        ),
        
        Divider(height: PrinterManager.getOptimalSpacing(context)),
        
        // Price
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'السعر:',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.voucherData['price'] ?? '0'} جنيه',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
                fontWeight: FontWeight.bold,
                color: AppColors.mainColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrintButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _printVoucher,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mainColor,
          padding: EdgeInsets.symmetric(
            vertical: PrinterManager.getOptimalSpacing(context) * 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.print,
              size: PrinterManager.getOptimalFontSize(context, baseSize: 18.0),
              color: Colors.white,
            ),
            SizedBox(width: PrinterManager.getOptimalSpacing(context)),
            Text(
              'طباعة الفاتورة',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 16.0),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrinterSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'إعدادات الطابعة',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 16.0),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'عرض الطابعة (مم):',
              style: TextStyle(
                fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
              ),
            ),
            SizedBox(height: 8.h),
            DropdownButton<double>(
              value: _printerWidth,
              isExpanded: true,
              items: [58.0, 80.0, 112.0].map((width) {
                return DropdownMenuItem(
                  value: width,
                  child: Text('$width مم'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _printerWidth = value;
                    _isHorizontalLayout = PrinterManager.shouldUseHorizontalLayout(context);
                  });
                  PrinterManager.configurePrinterWidth(value);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateLayoutSettings();
            },
            child: Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  void _printVoucher() {
    // Implement actual printing logic here
    // You can use packages like esc_pos_utils, esc_pos_bluetooth, etc.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'جاري الطباعة...',
          style: TextStyle(
            fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
          ),
        ),
        backgroundColor: AppColors.mainColor,
      ),
    );
    
    // Simulate printing process
    Future.delayed(const Duration(seconds: 2), () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تمت الطباعة بنجاح!',
            style: TextStyle(
              fontSize: PrinterManager.getOptimalFontSize(context, baseSize: 14.0),
            ),
          ),
          backgroundColor: Colors.green,
        ),
      );
    });
  }
}



