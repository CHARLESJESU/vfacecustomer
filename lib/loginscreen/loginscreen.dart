import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/util/responsive_utils.dart';

import '../importantvariable/variables.dart';
import '../API Calls/apicallsmethod.dart' as api;

import 'forgotpassword.dart';
import '../Routingscreen/routingscreen.dart';
import 'loginsqlite/sqlitecodeforlogin.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = 'V.${packageInfo.version}';
    });
  }

  void showmessage(BuildContext context, String message, String ok) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Message'),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 25, right: 25),
              child: Text(
                message,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.start,
                overflow: TextOverflow.visible,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> performLogin() async {
    print("performLogin() called📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊");

    if (loginmobilenumber.text.isEmpty) {
      showmessage(context, "Please enter mobile number", "ok");
      return;
    }
    if (passwordController.text.isEmpty) {
      showmessage(context, "Please enter password", "ok");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Use hardcoded base URL
      final String hardcodedBaseUrl = vfaceproductionbaseurl;
      print("📊 Using hardcoded base URL: $hardcodedBaseUrl");

      // Step 1: Fetch base URL configuration
      print("📊 Calling fetchBaseUrl API...");
      final baseUrlResponse = await api.fetchBaseUrl(hardcodedBaseUrl);

      if (baseUrlResponse['success'] == true && baseurlresult != null) {
        print("✅ Base URL configuration loaded. Proceeding to login...");

        // Step 2: Perform Login
        final loginResponse = await api.loginpageapi(
          loginmobilenumber.text,
          passwordController.text,
          "https://${hardcodedBaseUrl}",
          baseurlresult?['vpid'] ?? 0,
        );

        final loginStatusCode = loginResponse['statusCode'] as int;
        final loginResponseBodyString = loginResponse['body'] as String;

        setState(() {
          _isLoading = false;
        });

        if (loginStatusCode == 200) {
          final loginResponseBodyData = json.decode(loginResponseBodyString);

          if (loginResponseBodyData != null &&
              loginResponseBodyData['responseData'] != null) {
            // Save complete login response data to SQLite
            print('🔄 Saving login response data...');
            await LoginSQLiteHelper.saveLoginResponseData(
              loginResponseBodyData,
              loginmobilenumber.text,
              passwordController.text,
            );
            print('✅ Login response data saved successfully');

            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const RoutingScreen()),
              );
            }
          } else {
            showmessage(context, "Invalid response from server", "ok");
          }
        } else {
          try {
            final errorBody = json.decode(loginResponseBodyString);
            showmessage(
              context,
              errorBody?['errordescription'] ?? "Login failed",
              "ok",
            );
          } catch (e) {
            showmessage(context, "Login failed", "ok");
          }
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        print("❌ Failed to load base URL configuration");
        showmessage(
          context,
          "Failed to load configuration. Please check base URL in variables.dart",
          "ok",
        );
      }
    } catch (e) {
      print("Error in performLogin(): $e");
      setState(() {
        _isLoading = false;
      });
      showmessage(context, "Network error. Please try again.", "ok");
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveUtils.getWidth(context);
    final screenHeight = ResponsiveUtils.getHeight(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.04),
                // Logo/Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: screenWidth * 0.22,
                        height: screenWidth * 0.22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(hostelialogo, fit: BoxFit.cover),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getPadding(context, 12)),
                      Text(
                        'Vface Login',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(
                            context,
                            20.625,
                          ),
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF5AE08),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.07,
                        ),
                        child: Card(
                          color: Colors.white,
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.06,
                              vertical: screenHeight * 0.04,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Enter Mobile Number",
                                  style: TextStyle(
                                    fontSize: ResponsiveUtils.getFontSize(
                                      context,
                                      18.75,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.hostelianyellow,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.04),
                                TextFormField(
                                  controller: loginmobilenumber,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    labelText: 'Mobile Number',
                                    prefixIcon: Icon(
                                      Icons.phone,
                                      color: Color(0xFFF5AE08),
                                    ),
                                    labelStyle: TextStyle(
                                      fontSize: ResponsiveUtils.getFontSize(
                                        context,
                                        15,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                TextFormField(
                                  controller: passwordController,
                                  obscureText: _obscureText,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(
                                      Icons.lock,
                                      color: Color(0xFFF5AE08),
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureText
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: Colors.grey,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscureText = !_obscureText;
                                        });
                                      },
                                    ),
                                    labelStyle: TextStyle(
                                      fontSize: ResponsiveUtils.getFontSize(
                                        context,
                                        15,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: ResponsiveUtils.getPadding(
                                    context,
                                    8,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const ForgetPasswordScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Forgot Password?',
                                      style: TextStyle(
                                        color: Color(0xFFF5AE08),
                                        fontWeight: FontWeight.w500,
                                        fontSize: ResponsiveUtils.getFontSize(
                                          context,
                                          14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                SizedBox(
                                  width: double.infinity,
                                  height: screenHeight * 0.07,
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            performLogin();
                                          },
                                    style:
                                        ElevatedButton.styleFrom(
                                          elevation: 4,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                          ),
                                          padding: EdgeInsets.zero,
                                          backgroundColor: null,
                                        ).copyWith(
                                          backgroundColor:
                                              WidgetStateProperty.resolveWith<
                                                Color?
                                              >((states) {
                                                if (states.contains(
                                                  WidgetState.disabled,
                                                )) {
                                                  return Colors.grey[400];
                                                }
                                                return null;
                                              }),
                                        ),
                                    child: Ink(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFF5AE08),
                                            Color(0xFFFFD700),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: _isLoading
                                            ? CircularProgressIndicator(
                                                color: Colors.white,
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Login',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize:
                                                          ResponsiveUtils.getFontSize(
                                                            context,
                                                            16.875,
                                                          ),
                                                      fontWeight:
                                                          FontWeight.w600,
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
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
                  child: Text(
                    _appVersion.isEmpty ? 'V.4.0.2' : _appVersion,
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Demo method to test the database structure with sample response data
}
