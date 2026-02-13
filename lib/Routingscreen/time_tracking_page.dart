import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'dart:io' show Platform;

class TimeTrackingPage extends StatefulWidget {
  const TimeTrackingPage({super.key});

  @override
  State<TimeTrackingPage> createState() => _TimeTrackingPageState();
}

class _TimeTrackingPageState extends State<TimeTrackingPage> {
  late final WebViewController _controller;

  bool _showWebView = false;
  int _selectedType = 0; // 0: None, 1: In Time, 2: Out Time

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

    // Handle camera permission requests for Android WebView
    if (Platform.isAndroid) {
      final androidController =
          _controller.platform as AndroidWebViewController;
      androidController.setOnPlatformPermissionRequest((
        PlatformWebViewPermissionRequest request,
      ) async {
        // Grant all requested permissions (camera, microphone, etc.)
        await request.grant();
      });
    }
  }

  Future<void> _handleTimeSelection(int type) async {
    if (_selectedType == type) {
      setState(() {
        _selectedType = 0;
        _showWebView = false;
      });
      return;
    }

    // Check camera permission
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) {
      setState(() {
        _selectedType = type;
        _showWebView = true;
        _loadUrl();
      });
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera Permission'),
            content: const Text(
              'Camera permission is required for face recognition. Please enable it in settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  openAppSettings();
                  Navigator.pop(context);
                },
                child: const Text('Settings'),
              ),
            ],
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission is required')),
        );
      }
    }
  }

  void _loadUrl() {
    String attendanceStatus = "";
    switch (_selectedType) {
      case 1:
        attendanceStatus = "1";
        break;
      case 2:
        attendanceStatus = "2";
        break;
      default:
        attendanceStatus = "1";
    }

    String url =
        "https://$vfaceproductionbaseurl/recognize_page?vSID=$vSID&vpoId=$vpoid&attendanceTypeId=1&activityId=0&attendanceStatus=$attendanceStatus&vbpId=$vbpid&vpTemplateId=$vptemplateID";
    print("Time Tracking URL: $url");
    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        title: const Text(
          'Time Tracking',
          style: TextStyle(color: Colors.black),
        ),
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
                    () => _handleTimeSelection(1),
                    isSelected: _selectedType == 1,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getWidth(context) * 0.04),
                Expanded(
                  child: _buildTimeButton(
                    context,
                    'Out Time',
                    Icons.logout,
                    () => _handleTimeSelection(2),
                    isSelected: _selectedType == 2,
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
                    : const Center(child: Text('Select In Time or Out Time')),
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
    VoidCallback? onPressed, {
    bool isSelected = false,
  }) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: onPressed != null
            ? (isSelected
                  ? const LinearGradient(
                      colors: [
                        AppColors.primarySkyBlue,
                        AppColors.vfacelightblue,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : const LinearGradient(
                      colors: [AppColors.lightBlue, AppColors.darkBlue],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ))
            : null,
        color: onPressed == null ? Colors.grey : null,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: AppColors.primarySkyBlue, width: 3)
            : null,
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: isSelected
                      ? Colors.orange.withOpacity(0.3)
                      : Colors.blue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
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
