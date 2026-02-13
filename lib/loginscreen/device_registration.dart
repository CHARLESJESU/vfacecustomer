import 'package:flutter/material.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:vface/util/responsive_utils.dart';
import '../API Calls/apicallsmethod.dart' as api;
import 'loginscreen.dart';
import 'loginsqlite/sqlitecodeforlogin.dart';

class DeviceRegistrationScreen extends StatefulWidget {
  const DeviceRegistrationScreen({super.key});

  @override
  State<DeviceRegistrationScreen> createState() =>
      _DeviceRegistrationScreenState();
}

class _DeviceRegistrationScreenState extends State<DeviceRegistrationScreen> {
  final TextEditingController _deviceIdController = TextEditingController();
  bool _isLoading = false;

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRegistration() async {
    final deviceId = _deviceIdController.text.trim();
    if (deviceId.isEmpty) {
      _showError('Please enter a Device ID');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await api.lookupdeviceapi(deviceId);

      if (response['success'] == true) {
        // Store device ID permanently in SQLite
        await LoginSQLiteHelper.saveDeviceID(deviceId, response['body']);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Loginscreen()),
          );
        }
      } else {
        _showError('Invalid Device ID. Please try again.');
      }
    } catch (e) {
      _showError('Connection error. Please check your internet.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveUtils.getWidth(context);
    final screenHeight = ResponsiveUtils.getHeight(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.05),
                // Logo as requested
                Container(
                  width: screenWidth * 0.25,
                  height: screenWidth * 0.25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.asset(hostelialogo, fit: BoxFit.contain),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // Brand Name
                Text(
                  'Vface',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: screenHeight * 0.08),
                // Heading
                Text(
                  'Device Registration',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.headingText,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                // Subtitle
                Text(
                  'Please link your Vface hardware device to continue setup.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.subtitleGray,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.06),
                // Input Label
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ENTER DEVICE ID',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.labelGray,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(height: 8),
                // Device ID Input
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _deviceIdController,
                    decoration: InputDecoration(
                      hintText: 'e.g. VF-9982-A1',
                      hintStyle: TextStyle(color: AppColors.hintGray),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppColors.borderGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppColors.borderGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppColors.primarySkyBlue,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24),
                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegistration,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: AppColors.primarySkyBlue.withOpacity(0.4),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primarySkyBlue,
                            AppColors.vfacelightblue,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: _isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Submit',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.15),
                // Footer
                Text(
                  'Can\'t find your Device ID?',
                  style: TextStyle(color: AppColors.labelGray, fontSize: 13),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'Contact Support',
                    style: TextStyle(
                      color: AppColors.primarySkyBlue,
                      fontWeight: FontWeight.bold,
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
