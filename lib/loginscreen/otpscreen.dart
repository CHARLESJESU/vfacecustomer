import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/loginscreen/setpasswordscreen.dart';
import 'package:vface/util/responsive_utils.dart';
import '../API Calls/apicallsmethod.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String? phoneNumber;

  const OtpVerifyScreen({super.key, required this.phoneNumber});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  String otpValue = '';
  String? otpError;
  bool isLoading = false;

  void validateOtp(String value) {
    setState(() {
      if (value.isEmpty) {
        otpError = 'OTP is required';
      } else if (value.length != 6) {
        otpError = 'OTP must be 4 digits';
      } else if (!RegExp(r'^\d{6}$').hasMatch(value)) {
        otpError = 'OTP must contain only digits';
      } else {
        otpError = null;
      }
    });
  }

  Future<void> verifyButton() async {
    validateOtp(otpValue);

    if (otpError == null && otpValue.length == 6) {
      setState(() {
        isLoading = true;
      });
      try {
        final int mobileOtp = int.parse(otpValue);

        final dynamic rawResult = await otpscreenapi(mobileOtp);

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
                        SetPasswordScreen(phoneNumber: widget.phoneNumber),
                  ),
                );
                return;
              }
            } else {
              String errorMessage = 'Otp is invalild';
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
          content: Text('OTP is invalid'),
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

                // -------- TOP IMAGE --------
                Container(
                  width: double.infinity,
                  height: ResponsiveUtils.getHeight(context) * 0.22,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/otpscreen.png"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 20)),

                // -------- TITLE --------
                Text(
                  "Verify Code",
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 24),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 10)),

                // -------- SUBTITLE --------
                Text(
                  "Please enter the code we just sent\nto the number ${widget.phoneNumber}",
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 14),
                    color: Colors.grey,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 30)),

                // -------- OTP FIELD --------
                PinCodeTextField(
                  appContext: context,
                  length: 6,
                  keyboardType: TextInputType.number,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(10),
                    fieldHeight: ResponsiveUtils.getPadding(context, 45),
                    fieldWidth: ResponsiveUtils.getPadding(context, 45),
                    activeColor: Colors.grey.shade300,
                    inactiveColor: Colors.grey.shade300,
                    selectedColor: AppColors.primarySkyBlue,
                    activeFillColor: AppColors.lightBlueShade,
                    inactiveFillColor: AppColors.lightBlueShade,
                    selectedFillColor: AppColors.lightBlueShade,
                  ),
                  enableActiveFill: true,
                  onChanged: (value) {
                    otpValue = value;
                    // Optional: live-validate as user types
                    if (otpError != null) validateOtp(value);
                  },
                ),

                if (otpError != null) ...[
                  SizedBox(height: ResponsiveUtils.getPadding(context, 8)),
                  Text(otpError!, style: const TextStyle(color: Colors.red)),
                ],

                SizedBox(height: ResponsiveUtils.getPadding(context, 10)),

                // ---------- RESEND CODE ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive OTP? ",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: ResponsiveUtils.getFontSize(context, 14),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        "Resend Code",
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 40)),

                // ---------- VERIFY BUTTON (Gradient) ----------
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
                        : () {
                            verifyButton();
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
                            "Verify",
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

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
