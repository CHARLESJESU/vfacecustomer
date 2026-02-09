import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/Routingscreen/routingscreen.dart';
import 'package:vface/loginscreen/forgotpassword.dart';
import 'package:vface/util/responsive_utils.dart';


import '../../importantvariable/variables.dart';
import '../../API Calls/apicallsmethod.dart';
import '../loginsqlite/sqlitecodeforlogin.dart';

class LoginPasswordScreen extends StatefulWidget {
  final String mobileNumber;
  final String baseURL;
  final int vpid;
  final String companyName;

  const LoginPasswordScreen({
    super.key,
    required this.mobileNumber,
    required this.baseURL,
    required this.vpid,
    required this.companyName,
  });

  @override
  State<LoginPasswordScreen> createState() => _LoginPasswordScreenState();
}

class _LoginPasswordScreenState extends State<LoginPasswordScreen> {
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

  Future<void> loginr() async {
    print("loginr() called📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊");

    if (passwordController.text.isEmpty) {
      showmessage(context, "Please enter password", "ok");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Check if baseurlresult is available
      if (baseurlresult == null) {
        setState(() {
          _isLoading = false;
        });
        showmessage(context, "Base URL not loaded. Please try again.", "ok");
        return;
      }

      final response = await loginpageapi(
        widget.mobileNumber,
        passwordController.text,
        widget.baseURL,
        widget.vpid,
      );

      final statusCode = response['statusCode'] as int;
      final responseBodyString = response['body'] as String;

      print("Login HTTP status: $statusCode");

      // Print response body in chunks to avoid truncation
      print("Login HTTP response length: ${responseBodyString.length}");
      const chunkSize = 800;
      for (int i = 0; i < responseBodyString.length; i += chunkSize) {
        final end = (i + chunkSize < responseBodyString.length)
            ? i + chunkSize
            : responseBodyString.length;
        final chunk = responseBodyString.substring(i, end);
        print("Login HTTP response chunk ${(i ~/ chunkSize) + 1}: $chunk");
      }

      setState(() {
        _isLoading = false;
      });

      if (statusCode == 200) {
        try {
          final responseBodyData = json.decode(responseBodyString);

          if (responseBodyData['responseData'] != null) {
            if (responseBodyData['responseData']['profileImage'] != null) {
              print(
                "📸 ProfileImage found in responseData: ${responseBodyData['responseData']['profileImage']}",
              );
            } else {
              print("⚠️ ProfileImage NOT found in responseData");
            }
          }

          if (responseBodyData['vsid'] != null) {
            print("📊 VSID: ${responseBodyData['vsid']}");
          }

          if (responseBodyData != null &&
              responseBodyData['responseData'] != null) {
            // Save complete login response data to SQLite after successful login
            print('🔄 Saving login response data...');
            await LoginSQLiteHelper.saveLoginResponseData(
              responseBodyData,
              widget.mobileNumber,
              passwordController.text,
            );
            print('✅ Login response data saved successfully');

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const RoutingScreen()),
            );
          } else {
            showmessage(context, "Invalid response from server", "ok");
          }
        } catch (e) {
          print("Error parsing login response: $e");
          showmessage(context, "Failed to process login response", "ok");
        }
      } else {
        try {
          final errorBody = json.decode(responseBodyString);
          setState(() {
            loginresponsebody = errorBody;
          });
          showmessage(
            context,
            errorBody?['errordescription'] ?? "Login failed",
            "ok",
          );
        } catch (e) {
          print("Error parsing error response: $e");
          showmessage(context, "Login failed", "ok");
        }
        print(responseBodyString + "📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊📊");
      }
    } catch (e) {
      print("Error in loginr(): $e");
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
      appBar: AppBar(
        title: const Text(
          'Enter Password',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.hostelianyellow,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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
                        widget.companyName,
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
                      SizedBox(height: 4),
                      Text(
                        widget.mobileNumber,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 15),
                          color: Colors.grey[600],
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
                                  "Enter Your Password",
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
                                  controller: passwordController,
                                  keyboardType: TextInputType.visiblePassword,
                                  obscureText: _obscureText,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(
                                      Icons.lock,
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
                                  ),
                                ),
                                SizedBox(
                                  height: ResponsiveUtils.getPadding(
                                    context,
                                    8,
                                  ),
                                ),
                             //   Align(
                               //   alignment: Alignment.centerRight,
                                //  child: TextButton(
                                  //  onPressed: () {
                                      // Navigate to forgot password
                                   //    Navigator.push(context, MaterialPageRoute(builder: (context)=> ForgetPasswordScreen()));
                                  //  },
                                   // child: Text(
                                   //   'Forgot Password?',
                                   //   style: TextStyle(
                                    //    color: Color(0xFFF5AE08),
                                    //    fontWeight: FontWeight.w500,
                                   //   ),
                                 //   ),
                                //  ),
                              //  ),
                                SizedBox(height: screenHeight * 0.03),
                                SizedBox(
                                  width: double.infinity,
                                  height: screenHeight * 0.07,
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            loginr();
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
                                                    Icons.login,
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
}
