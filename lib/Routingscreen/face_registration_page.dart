import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:vface/util/responsive_utils.dart';
import 'package:vface/importantvariable/variables.dart';

class FaceRegistrationPage extends StatefulWidget {
  const FaceRegistrationPage({super.key});

  @override
  State<FaceRegistrationPage> createState() => _FaceRegistrationPageState();
}

class _FaceRegistrationPageState extends State<FaceRegistrationPage> {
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
  }

  void _handleTimeSelection(int type) {
    setState(() {
      if (_selectedType == type) {
        _selectedType = 0;
        _showWebView = false;
      } else {
        _selectedType = type;
        _showWebView = true;
        _loadUrl();
      }
    });
  }

  void _loadUrl() {
    String attendanceStatus = "";
    switch (_selectedType) {
      case 1:
        // Original code had 0 for both, maintaining that but using switch
        attendanceStatus = "0";
        break;
      case 2:
        attendanceStatus = "0";
        break;
      default:
        attendanceStatus = "0";
    }

    String url =
        "https://$vfaceproductionbaseurl/register_page?vSID=$vSID&vpoId=$vpoid&attendanceTypeId=0&activityId=0&attendanceStatus=$attendanceStatus&vbpId=0&vpTemplateId=$vptemplateID";
    print("Face Registration URL: $url");
    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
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
                      colors: [Color(0xFFF5AE08), Color(0xFFFFD700)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ))
            : null,
        color: onPressed == null ? Colors.grey : null,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: const Color(0xFFF5AE08), width: 3)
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
