import 'package:flutter/material.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/loginscreen/loginscreen.dart';
import 'package:vface/util/responsive_utils.dart';
import '../API Calls/apicallsmethod.dart';
import 'dart:convert';

class Changepasswordscreen extends StatefulWidget {
  final String? phoneNumber;
  const Changepasswordscreen({Key? key, required this.phoneNumber})
    : super(key: key);

  @override
  State<Changepasswordscreen> createState() => _ChangepasswordscreenState();
}

class _ChangepasswordscreenState extends State<Changepasswordscreen> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController oldPasswordController = TextEditingController();
  String? passwordError;
  bool isLoading = false;

  bool validatePasswords() {
    setState(() {
      final oldPass = oldPasswordController.text.trim();
      final newPass = newPasswordController.text.trim();
      final confirmPass = confirmPasswordController.text.trim();

      if (oldPass.isEmpty) {
        passwordError = 'Old password is required';
      } else if (newPass.isEmpty || confirmPass.isEmpty) {
        passwordError = 'Both password fields are required';
      } else if (newPass.length < 6) {
        passwordError = 'Password must be at least 6 characters';
      } else if (newPass != confirmPass) {
        passwordError = 'Passwords do not match';
      } else {
        passwordError = null;
      }
    });

    final valid = passwordError == null;
    if (valid) {
      // If validation passes, proceed to perform the reset action
      resetPasswordButton();
    }
    return valid;
  }

  Future<void> resetPasswordButton() async {
    // Assumes validation already performed by validatePasswords()
    setState(() {
      isLoading = true;
    });

    try {
      await fetchLoginData();
      // Call API - passing the confirm password
      final dynamic rawResult = await changepasswordapi(
        oldPasswordController.text.trim(),
        confirmPasswordController.text.trim(),
      );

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
              // stop loading before navigation to avoid state updates after navigation
              setState(() {
                isLoading = false;
              });
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => Loginscreen()),
                (route) => false,
              );
              return;
            }
          } else {
            String errorMessage = 'Failed to reset password';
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
          SnackBar(
            content: Text('Network error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    oldPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.getPadding(context, 24),
            vertical: ResponsiveUtils.getPadding(context, 20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),

              /// Title
              Text(
                "Set New Password",
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 22),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              SizedBox(height: ResponsiveUtils.getPadding(context, 6)),

              /// Subtitle
              Text(
                "Enter a different password than the previous",
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 14),
                  color: Colors.grey,
                ),
              ),

              SizedBox(height: ResponsiveUtils.getPadding(context, 30)),

              /// Old Password TextField
              TextField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Old Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),

              /// New Password TextField
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "New Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// Confirm Password TextField
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Confirm Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              if (passwordError != null) ...[
                const SizedBox(height: 8),
                Text(passwordError!, style: const TextStyle(color: Colors.red)),
              ],

              SizedBox(height: ResponsiveUtils.getPadding(context, 40)),

              /// Bottom Image
              Center(
                child: Image.asset(
                  "assets/changepasswordscreen.png",
                  height: ResponsiveUtils.getHeight(context) * 0.25,
                ),
              ),

              SizedBox(height: ResponsiveUtils.getPadding(context, 30)),

              /// Reset Password Button (Gradient)
              Container(
                width: double.infinity,
                height: 55,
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
                          print(widget.phoneNumber);
                          validatePasswords();
                          Navigator.pop(context);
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
                          "Change Password",
                          style: TextStyle(
                            fontSize: ResponsiveUtils.getFontSize(context, 16),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
