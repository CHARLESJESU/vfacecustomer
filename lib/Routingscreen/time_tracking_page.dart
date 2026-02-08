import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';

class TimeTrackingPage extends StatefulWidget {
  const TimeTrackingPage({super.key});

  @override
  State<TimeTrackingPage> createState() => _TimeTrackingPageState();
}

class _TimeTrackingPageState extends State<TimeTrackingPage> {
  late final WebViewController _controller;

  bool _showWebView = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
        ),
      );
  }

  void _handleInTime() {
    setState(() {
      _showWebView = true;
    });
    String url = "https://$vfaceproductionbaseurl/recognize_page?vSID=$vSID&vpoId=$vpoid&attendanceTypeId=1&activityId=0&attendanceStatus=1&vbpId=$vbpid&vpTemplateId=$vptemplateID";
    print("in Time URL: $url");
    _controller.loadRequest(Uri.parse(url));
  }

  void _handleOutTime() {
    setState(() {
      _showWebView = true;
    });
    String url = "https://$vfaceproductionbaseurl/recognize_page?vSID=$vSID&vpoId=$vpoid&attendanceTypeId=1&activityId=0&attendanceStatus=2&vbpId=$vbpid&vpTemplateId=$vptemplateID";
    print("in Time URL: $url");
    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Time Tracking', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTimeButton(
                    context,
                    'In Time',
                    Icons.login,
                    _handleInTime,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getWidth(context) * 0.04),
                Expanded(
                  child: _buildTimeButton(
                    context,
                    'Out Time',
                    Icons.logout,
                    _handleOutTime,
                  ),
                ),
              ],
            ),
            SizedBox(height: ResponsiveUtils.getHeight(context) * 0.03),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: _showWebView
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: WebViewWidget(controller: _controller),
                      )
                    : const Center(
                        child: Text('Select In Time or Out Time'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback? onPressed,
  ) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: onPressed != null
            ? const LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        color: onPressed == null ? Colors.grey : null,
        borderRadius: BorderRadius.circular(12),
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
