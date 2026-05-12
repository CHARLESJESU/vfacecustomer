import 'package:flutter/material.dart';
import '../Colorcodes/colorcode.dart';
import '../util/responsive_utils.dart';
import 'qr_scanner_page.dart';
import 'mobile_number_page.dart';

class UPIPaymentOptionsPage extends StatelessWidget {
  const UPIPaymentOptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Payment'),
        backgroundColor: AppColors.vfacedarkblue,
      ),
      body: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 24)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const QRScannerPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C27B0),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.getPadding(context, 16)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Scan QR',
                  style: TextStyle(fontSize: ResponsiveUtils.getFontSize(context, 16), fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MobileNumberPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.vfacedarkblue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.getPadding(context, 16)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Mobile Number',
                  style: TextStyle(fontSize: ResponsiveUtils.getFontSize(context, 16), fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
