import 'package:flutter/material.dart';
import 'package:vface/API%20Calls/apicallsmethod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:lottie/lottie.dart';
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
  bool _urlLoaded = false;
  bool _minimumTimeElapsed = false;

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
            // Disable scrolling, zooming, and pinch zoom
            _controller.runJavaScript('''
              // Disable scroll
              document.body.style.overflow = 'hidden';
              document.documentElement.style.overflow = 'hidden';
              
              // Disable touch actions (pinch zoom, pan)
              document.body.style.touchAction = 'none';
              document.documentElement.style.touchAction = 'none';
              
              // Update viewport meta to disable user scaling
              var viewport = document.querySelector('meta[name="viewport"]');
              if (viewport) {
                viewport.setAttribute('content', 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no');
              } else {
                var meta = document.createElement('meta');
                meta.name = 'viewport';
                meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
                document.head.appendChild(meta);
              }
              
              // Prevent pinch zoom gesture
              document.addEventListener('gesturestart', function(e) { e.preventDefault(); }, {passive: false});
              document.addEventListener('gesturechange', function(e) { e.preventDefault(); }, {passive: false});
              document.addEventListener('gestureend', function(e) { e.preventDefault(); }, {passive: false});
              
              // Prevent wheel zoom
              document.addEventListener('wheel', function(e) { if(e.ctrlKey) e.preventDefault(); }, {passive: false});
            ''');
            _urlLoaded = true;
            _checkAndHideLoading();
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
    // Start minimum 1 second timer
    Future.delayed(const Duration(seconds: 1), () {
      _minimumTimeElapsed = true;
      _checkAndHideLoading();
    });

    await fetchLoginData();
        int tempvptemplateid = 0;
    if(globalloginData?['vptemplateID']==29||globalloginData?['vptemplateID']==1){
  tempvptemplateid=2;
    }
    else if(globalloginData?['vptemplateID']==41||globalloginData?['vptemplateID']==42){
  tempvptemplateid=43;
    }
    else{
      tempvptemplateid=globalloginData?['vptemplateID']??0;
    }
    String url =
        "https://$vfaceproductionbaseurl/recognize_page?vSID=${globalloginData?['vsid']}&vpoId=${globalloginData?['vpoid']}&attendanceTypeId=${widget.attendanceTypeId}&activityId=${widget.activityId}&attendanceStatus=${widget.attendanceStatus}&vbpId=${globalloginData?['vbpId']}&vpTemplateId=$tempvptemplateid";
    _controller.loadRequest(Uri.parse(url));
    print("Regular Attendance URL: $url");
  }

  void _checkAndHideLoading() {
    if (_urlLoaded && _minimumTimeElapsed && mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // Comprehensive WebView cleanup
    try {
      _controller.clearCache();
      _controller.clearLocalStorage();
      _controller.runJavaScript('window.location.reload();');
    } catch (e) {
      // Handle any disposal errors silently
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Comprehensive WebView cleanup before navigating back
        try {
          await _controller.runJavaScript('window.location.reload();');
          await _controller.clearCache();
          await _controller.clearLocalStorage();
        } catch (e) {
          // Handle any errors silently
        }
        return true;
      },
      child: Scaffold(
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
          onPressed: () async {
            // Comprehensive WebView cleanup before navigating back
            try {
              await _controller.runJavaScript('window.location.reload();');
              await _controller.clearCache();
              await _controller.clearLocalStorage();
            } catch (e) {
              // Handle any errors silently
            }
            Navigator.pop(context);
          },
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
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Lottie.asset(
                      'assets/animations/Face Scan - Gray.json',
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
