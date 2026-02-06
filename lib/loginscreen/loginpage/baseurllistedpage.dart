import 'package:flutter/material.dart';
import 'package:vface/util/responsive_utils.dart';

import '../../Colorcodes/colorcode.dart';
import '../../importantvariable/variables.dart';
import '../../API Calls/apicallsmethod.dart' as api;
import 'loginpassword.dart';

class BaseUrlListedPage extends StatefulWidget {
  final List<Map<String, dynamic>> baseUrlList;
  final String mobileNumber;

  const BaseUrlListedPage({
    super.key,
    required this.baseUrlList,
    required this.mobileNumber,
  });

  @override
  State<BaseUrlListedPage> createState() => _BaseUrlListedPageState();
}

class _BaseUrlListedPageState extends State<BaseUrlListedPage> {
  int? selectedIndex;
  bool _isLoading = false;
  bool _isAutoNavigating = false;

  @override
  void initState() {
    super.initState();
    // If only one company exists, automatically navigate to password screen
    if (widget.baseUrlList.length == 1) {
      _isAutoNavigating = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final selected = widget.baseUrlList[0];
        navigateToPasswordScreen(
          selected['baseURL'] ?? '',
          selected['vpid'] ?? 0,
          selected['companyName'] ?? 'Company',
        );
      });
    }
  }

  void showMessage(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Message'),
          content: Text(message),
          actions: [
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

  Future<void> navigateToPasswordScreen(
    String baseURL,
    int vpid,
    String companyName,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Step 1: Store the selected baseURL to mainbaseurl variable
      print('📌 Storing baseURL to mainbaseurl: $baseURL');
 await api.baseurl(baseURL);

      // Step 3: Check if baseurl() was successful
      if (baseurlresult != null) {
        print('✅ baseurl() completed successfully');
        print('✅ baseurlresult: $baseurlresult');

        // Step 4: Navigate to password screen only if everything is successful
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginPasswordScreen(
                mobileNumber: widget.mobileNumber,
                baseURL: baseURL,
                vpid: vpid,
                companyName: companyName,
              ),
            ),
          );
        }
      } else {
        print('❌ Failed to load baseURL data');
        if (mounted) {
          showMessage(
            context,
            'Failed to load company data. Please try again.',
          );
        }
      }
    } catch (e) {
      print('❌ Error in navigateToPasswordScreen: $e');
      if (mounted) {
        showMessage(context, 'An error occurred. Please try again.');
      }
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

    // If auto-navigating with single company, show loading screen
    if (_isAutoNavigating) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFFF5AE08),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Redirecting to login...',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 14),
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Select Your Company',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.hostelianyellow,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * 0.02),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                  child: Text(
                    'Choose your company to continue login',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.getFontSize(context, 16.875),
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                Expanded(
                  child: widget.baseUrlList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.business_outlined,
                                size: screenWidth * 0.2,
                                color: Colors.grey[400],
                              ),
                              SizedBox(
                                height: ResponsiveUtils.getPadding(context, 16),
                              ),
                              Text(
                                'No companies found',
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.getFontSize(
                                    context,
                                    16.875,
                                  ),
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: widget.baseUrlList.length,
                          itemBuilder: (context, index) {
                            final item = widget.baseUrlList[index];
                            final isSelected = selectedIndex == index;

                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: screenHeight * 0.015,
                              ),
                              child: Card(
                                elevation: isSelected ? 8 : 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.hostelianyellow
                                        : Colors.grey[300]!,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedIndex = index;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: EdgeInsets.all(screenWidth * 0.04),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: screenWidth * 0.14,
                                          height: screenWidth * 0.14,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.hostelianyellow
                                                      .withValues(alpha: 0.1)
                                                : Colors.grey[100],
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.business,
                                            color: isSelected
                                                ? AppColors.hostelianyellow
                                                : Colors.grey[600],
                                            size: screenWidth * 0.08,
                                          ),
                                        ),
                                        SizedBox(width: screenWidth * 0.04),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['companyName'] ??
                                                    'Company',
                                                style: TextStyle(
                                                  fontSize:
                                                      ResponsiveUtils.getFontSize(
                                                        context,
                                                        16.875,
                                                      ),
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected
                                                      ? AppColors
                                                            .hostelianyellow
                                                      : Colors.black87,
                                                ),
                                              ),
                                              SizedBox(
                                                height:
                                                    ResponsiveUtils.getPadding(
                                                      context,
                                                      4,
                                                    ),
                                              ),
                                              Text(
                                                item['unitName'] ?? 'Unit',
                                                style: TextStyle(
                                                  fontSize:
                                                      ResponsiveUtils.getFontSize(
                                                        context,
                                                        14.25,
                                                      ),
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              SizedBox(
                                                height:
                                                    ResponsiveUtils.getPadding(
                                                      context,
                                                      4,
                                                    ),
                                              ),
                                              Text(
                                                item['baseURL'] ?? '',
                                                style: TextStyle(
                                                  fontSize:
                                                      ResponsiveUtils.getFontSize(
                                                        context,
                                                        12,
                                                      ),
                                                  color: Colors.grey[500],
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color: AppColors.hostelianyellow,
                                            size: screenWidth * 0.06,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                SizedBox(height: screenHeight * 0.02),
                SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.07,
                  child: ElevatedButton(
                    onPressed: selectedIndex == null || _isLoading
                        ? null
                        : () {
                            final selected = widget.baseUrlList[selectedIndex!];
                            navigateToPasswordScreen(
                              selected['baseURL'] ?? '',
                              selected['vpid'] ?? 0,
                              selected['companyName'] ?? 'Company',
                            );
                          },
                    style:
                        ElevatedButton.styleFrom(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: EdgeInsets.zero,
                          backgroundColor: null,
                        ).copyWith(
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color?>((states) {
                                if (states.contains(WidgetState.disabled)) {
                                  return Colors.grey[400];
                                }
                                return null;
                              }),
                        ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: selectedIndex == null || _isLoading
                            ? null
                            : const LinearGradient(
                                colors: [Color(0xFFF5AE08), Color(0xFFFFD700)],
                              ),
                        color: selectedIndex == null || _isLoading
                            ? Colors.grey[400]
                            : null,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Continue Login',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: screenWidth * 0.045,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
