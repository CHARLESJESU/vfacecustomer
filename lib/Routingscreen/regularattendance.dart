import 'package:flutter/material.dart';
import 'package:vface/API%20Calls/apicallsmethod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'dart:io' show Platform;

class RegularAttendance extends StatefulWidget {
  final String appBarTitle;
  final int attendanceTypeId;
  final int activityId;
  final int attendanceStatus;

  const RegularAttendance({
    super.key,
    required this.appBarTitle,
    required this.attendanceTypeId,
    required this.activityId,
    required this.attendanceStatus,
  });

  @override
  State<RegularAttendance> createState() => _RegularAttendanceState();
}

class _RegularAttendanceState extends State<RegularAttendance> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _requestCameraPermissionAndLoadUrl();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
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
        await request.grant();
      });
    }
  }

  Future<void> _requestCameraPermissionAndLoadUrl() async {
    var status = await Permission.camera.status;

    if (!status.isGranted) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) {
      _loadUrl();
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        _showPermissionDialog();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission is required')),
        );
        Navigator.pop(context);
      }
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission'),
        content: const Text(
          'Camera permission is required for face recognition. Please enable it in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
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

  void _loadUrl() async {
    await fetchLoginData();
    String url =
        "https://$vfaceproductionbaseurl/register_page?vSID=${globalloginData?['vsid']}&vpoId=${globalloginData?['vpoid']}&attendanceTypeId=${widget.attendanceTypeId}&activityId=${widget.activityId}&attendanceStatus=${widget.attendanceStatus}&vbpId=${globalloginData?['vbpId']}&vpTemplateId=${globalloginData?['vptemplateID']}";
    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        title: Text(
          widget.appBarTitle,
          style: const TextStyle(color: Colors.black),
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
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: WebViewWidget(controller: _controller),
              ),
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primarySkyBlue,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
