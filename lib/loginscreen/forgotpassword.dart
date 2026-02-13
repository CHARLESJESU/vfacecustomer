import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:vface/loginscreen/loginscreen.dart';
import 'package:vface/loginscreen/otpscreen.dart';
import 'package:vface/util/responsive_utils.dart';

import '../API Calls/apicallsmethod.dart' as api;

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController phoneController = TextEditingController();
  String? phoneError;
  // loading state to show buffering in the submit button
  bool isLoading = false;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void validatePhoneNumber(String value) {
    setState(() {
      if (value.isEmpty) {
        phoneError = "Phone number is required";
      } else if (value.length != 10) {
        phoneError = "Phone number must be exactly 10 digits";
      } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
        phoneError = "Phone number must contain only digits";
      } else {
        phoneError = null;
      }
    });
  }

  Future<void> submitPhoneNumber() async {
    validatePhoneNumber(phoneController.text);

    if (phoneError == null && phoneController.text.length == 10) {
      setState(() {
        isLoading = true;
      });
      try {
        emailOrPhone = phoneController.text;
        await api.baseurl(mainbaseurl);
        final dynamic rawResult = await api.forgetpasswordapi();

        if (rawResult is Map<String, dynamic>) {
          final dynamic bodyData = rawResult['body'];
          Map<String, dynamic>? body;

          if (bodyData is String) {
            try {
              body = jsonDecode(bodyData) as Map<String, dynamic>;
            } catch (e) {
              body = null;
            }
          } else if (bodyData is Map<String, dynamic>) {
            body = bodyData;
          }

          if (body != null) {
            final String? statusCode = body['statusCode']?.toString();

            if (statusCode == "200") {
              if (mounted) {
                // stop loading before navigation to avoid state updates after navigation issues
                setState(() {
                  isLoading = false;
                });
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OtpVerifyScreen(phoneNumber: emailOrPhone),
                  ),
                );
                return;
              }
            } else {
              String errorMessage = 'Phone number not found';
              final String? errorDesc = body['errordescription']?.toString();
              if (errorDesc != null && errorDesc.isNotEmpty) {
                errorMessage = errorDesc;
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(errorMessage),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invalid response format'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Invalid response format'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Network error. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        // ensure loading is stopped unless we've already navigated away
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number is invalid'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.getPadding(context, 24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: ResponsiveUtils.getPadding(context, 20)),

                // ---------- TOP IMAGE ----------
                Container(
                  width: double.infinity,
                  height: ResponsiveUtils.getHeight(context) * 0.25,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/forgotpasswordscreen.png"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 30)),

                // ---------- TITLE ----------
                Text(
                  "Forget Password",
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 24),
                    fontWeight: FontWeight.bold,
                    color: AppColors.cinefoblue2,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 8)),

                // ---------- SUBTITLE ----------
                Text(
                  "Enter your registered Phone Number below",
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 14),
                    color: Colors.grey,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 25)),

                // ---------- PHONE LABEL ----------
                Text(
                  "Phone",
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 16),
                    fontWeight: FontWeight.w600,
                    color: AppColors.cinefoblue2,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 10)),

                // ---------- PHONE TEXT FIELD ----------
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  onChanged: validatePhoneNumber,
                  decoration: InputDecoration(
                    hintText: "Enter your phone number",
                    filled: true,
                    fillColor: Colors.yellow.shade50,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.getPadding(context, 16),
                      vertical: ResponsiveUtils.getPadding(context, 14),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                    errorText: phoneError,
                    counterText: "", // Hide the character counter
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 10)),

                // ---------- SIGN IN LINK ----------
                Row(
                  children: [
                    Text(
                      "Remember the password?",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: ResponsiveUtils.getFontSize(context, 14),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Loginscreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Sign in",
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 40)),

                // ---------- GRADIENT SUBMIT BUTTON ----------
                Container(
                  width: double.infinity,
                  height: ResponsiveUtils.getHeight(context) * 0.07,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primarySkyBlue,
                        AppColors.vfacelightblue,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            await submitPhoneNumber();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: ResponsiveUtils.getPadding(context, 24),
                            height: ResponsiveUtils.getPadding(context, 24),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            "Submit",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveUtils.getFontSize(
                                context,
                                18,
                              ),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),
              ], // children
            ), // Column
          ), // Padding
        ), // SingleChildScrollView
      ), // SafeArea
    ); // Scaffold
  }
}
