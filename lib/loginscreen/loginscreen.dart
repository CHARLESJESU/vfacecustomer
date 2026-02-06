import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/util/responsive_utils.dart';


import '../importantvariable/variables.dart';
import '../API Calls/apicallsmethod.dart' as api;
import 'loginpage/baseurllistedpage.dart';
import 'loginpage/loginpassword.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  bool _isLoading = false;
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

  Future<void> checkMobileNumber() async {
    print("checkMobileNumber() called📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊");

    if (loginmobilenumber.text.isEmpty) {
      showmessage(context, "Please enter mobile number", "ok");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await api.baseurlcheckformobilenumberapi(
        loginmobilenumber.text,
      );
      print(
        "Mobile number check API response:📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊$response",
      );

      final statusCode = response['statusCode'] as int;
      final responseBodyString = response['body'] as String;

      print("API status: $statusCode");

      // Print response body in chunks to avoid truncation
      print("API response length: ${responseBodyString.length}");
      const chunkSize = 800;
      for (int i = 0; i < responseBodyString.length; i += chunkSize) {
        final end = (i + chunkSize < responseBodyString.length)
            ? i + chunkSize
            : responseBodyString.length;
        final chunk = responseBodyString.substring(i, end);
        print("API response chunk ${(i ~/ chunkSize) + 1}: $chunk");
      }

      setState(() {
        _isLoading = false;
      });

      if (statusCode == 200) {
        try {
          final responseBody = json.decode(responseBodyString);

          // Extract baseURL list from responseData
          List<Map<String, dynamic>> baseUrlList = [];
          if (responseBody['responseData'] != null) {
            var responseData = responseBody['responseData'];
            if (responseData is List) {
              // If responseData is a list
              for (var item in responseData) {
                if (item['baseURL'] != null) {
                  baseUrlList.add({
                    'baseURL': item['baseURL'],
                    'vpid': item['vpid'] ?? 0,
                    'companyName': item['companyName'] ?? '',
                    'unitName': item['unitName'] ?? '',
                  });
                }
              }
            } else if (responseData is Map) {
              // If responseData is a single object
              if (responseData['baseURL'] != null) {
                baseUrlList.add({
                  'baseURL': responseData['baseURL'],
                  'vpid': responseData['vpid'] ?? 0,
                  'companyName': responseData['companyName'] ?? '',
                  'unitName': responseData['unitName'] ?? '',
                });
              }
            }
          }

          print("📊 Extracted BaseURL List: $baseUrlList");

          // Navigate based on baseURL count
          if (baseUrlList.isEmpty) {
            showmessage(
              context,
              "No companies found for this mobile number",
              "ok",
            );
          } else if (baseUrlList.length == 1) {
            // If only one baseURL, call baseurl API and navigate to password screen
            print("📊 Single baseURL found, calling baseurl API...");
            await api.baseurl(baseUrlList[0]['baseURL']);
            print("masssa ${baseUrlList[0]['baseURL']}");
            if (baseurlresult != null) {
              print("✅ baseurlresult loaded successfully");
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LoginPasswordScreen(
                    mobileNumber: loginmobilenumber.text,
                    baseURL: baseUrlList[0]['baseURL'] ?? '',
                    vpid: baseUrlList[0]['vpid'] ?? 0,
                    companyName: baseUrlList[0]['companyName'] ?? 
                                baseUrlList[0]['unitName'] ?? 
                                'Login',
                  ),
                ),
              );
            } else {
              print("❌ baseurlresult is null");
              showmessage(
                context,
                "Failed to load base URL. Please try again.",
                "ok",
              );
            }
          } else {
            // If multiple baseURLs, navigate to list page
            print("📊 Multiple baseURLs found, navigating to list page...");
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BaseUrlListedPage(
                  baseUrlList: baseUrlList,
                  mobileNumber: loginmobilenumber.text,
                ),
              ),
            );
          }
        } catch (e) {
          print("Error parsing response: $e");
          showmessage(context, "Failed to process response", "ok");
        }
      } else {
        try {
          final errorBody = json.decode(responseBodyString);
          showmessage(
            context,
            errorBody?['errordescription'] ?? "Failed to verify mobile number",
            "ok",
          );
        } catch (e) {
          print("Error parsing error response: $e");
          showmessage(context, "Failed to verify mobile number", "ok");
        }
      }
    } catch (e) {
      print("Error in checkMobileNumber(): $e");
      setState(() {
        _isLoading = false;
      });
      showmessage(context, "Network error. Please try again.", "ok");
    }
  }

  @override
  void dispose() {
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
                        'Hostelian Login',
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
                                SizedBox(
                                  width: double.infinity,
                                  height: screenHeight * 0.07,
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            checkMobileNumber();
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
                                                    'Continue',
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
