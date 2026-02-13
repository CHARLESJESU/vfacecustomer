import 'package:flutter/material.dart';
import 'package:vface/API%20Calls/apicallsmethod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'dart:io' show Platform;

class FaceRegistrationPage extends StatefulWidget {
  const FaceRegistrationPage({super.key});

  @override
  State<FaceRegistrationPage> createState() => _FaceRegistrationPageState();
}

class _FaceRegistrationPageState extends State<FaceRegistrationPage> {
  late final WebViewController _controller;

  bool _showWebView = false;
  bool _permissionDenied = false;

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
        await request.grant();
      });
    }

    // Check permission and load URL automatically
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissionAndLoad();
    });
  }

  Future<void> _checkPermissionAndLoad() async {
    // Check camera permission
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _showWebView = true;
          _loadUrl();
        });
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        setState(() {
          _permissionDenied = true;
        });
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera Permission'),
            content: const Text(
              'Camera permission is required for face registration. Please enable it in settings.',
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
        setState(() {
          _permissionDenied = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission is required')),
        );
      }
    }
  }

  void _loadUrl() async {
    await fetchLoginData();
    print("globallogindata : $globalloginData");
    String url =
        "https://$vfaceproductionbaseurl/register_page?vSID=${globalloginData?['vsid']}&vpoId=${globalloginData?['vpoid']}&attendanceTypeId=0&activityId=0&attendanceStatus=0&vbpId=${globalloginData?['vbpId']}&vpTemplateId=${globalloginData?['vptemplateID']}";
    print("Face Registration URL: $url");
    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        title: const Text(
          'Face Registration',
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
                    : _permissionDenied
                    ? const Center(
                        child: Text(
                          'Camera permission is required to register',
                        ),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
