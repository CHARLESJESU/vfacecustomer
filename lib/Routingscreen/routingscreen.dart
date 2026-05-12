import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:vface/util/responsive_utils.dart';
import '../Colorcodes/colorcode.dart';
import '../loginscreen/loginscreen.dart';
import 'face_registration_page.dart';
import 'payment_webview_page.dart';
import '../API Calls/apicallsmethod.dart' as api;
import '../loginscreen/loginsqlite/sqlitecodeforlogin.dart';
import 'upi_payment_options_page.dart';

class RoutingScreen extends StatelessWidget {
  const RoutingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldExit =
            await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Row(
                  children: [
                    Icon(
                      Icons.exit_to_app,
                      color: AppColors.primarySkyBlue,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text('Exit'),
                  ],
                ),
                content: const Text(
                  'Do you want to exit from VFace?',
                  style: TextStyle(fontSize: 16),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primarySkyBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Exit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ) ??
            false;

        if (shouldExit) {
          SystemNavigator.pop();
        }
        return false;
      },
      child: const Scaffold(
        backgroundColor: AppColors.backgroundGray,
        body: SafeArea(child: HomeScreen()),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoadingData = false;
  bool _isRefreshingWallet = false;
  double _walletBalance = 0.0;
  String _upiId = '';
  String _defaultPaymentMethod = 'wallet'; // 'wallet' or 'upi'

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    setState(() => _isLoadingData = true);

    try {
      await api.fetchLoginData();
      await _fetchWalletBalance();
      await api.servicelistingapi();
    } catch (e) {
      // Handle error silently
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _fetchWalletBalance() async {
    if (mounted) {
      setState(() => _isRefreshingWallet = true);
    }

    try {
      if (globalloginData == null) {
        await api.fetchLoginData();
      }

      final walletResponse = await api.lookupwallentbyvmidandvmtypeid(
        globalloginData?['vmTypeId'] as int?,
        globalloginData?['vmid'] as int?,
      );
      _updateWalletBalance(walletResponse['body'] as String?);
    } catch (e) {
      // Handle error silently
    } finally {
      if (mounted) {
        setState(() => _isRefreshingWallet = false);
      }
    }
  }

  String? _extractCashInBaseUrl(String? responseBody) {
    if (responseBody == null || responseBody.isEmpty) {
      return null;
    }

    try {
      final decodedBody = jsonDecode(responseBody);
      if (decodedBody is Map<String, dynamic>) {
        final responseResult = decodedBody['result'];
        if (responseResult is Map<String, dynamic>) {
          return responseResult['baseurl']?.toString();
        }
      }
    } catch (e) {
      return null;
    }

    return null;
  }

  Future<void> _showTopupDialog() async {
    final controller = TextEditingController();
    String? fieldError;
    bool isLoading = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setStateDialog) => AlertDialog(
          title: const Text('Topup Wallet'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  errorText: fieldError,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final input = controller.text.trim();
                      final amount = double.tryParse(input) ?? -1;
                      if (amount <= 0) {
                        setStateDialog(() => fieldError = 'Enter amount greater than zero');
                        return;
                      }
                      if (amount > _walletBalance) {
                        setStateDialog(() => fieldError = 'Amount exceeds wallet balance');
                        return;
                      }

                      setStateDialog(() => isLoading = true);
                      final resp = await api.vcashincreateapi(amount);
                      setStateDialog(() => isLoading = false);

                      if (resp['success'] == true) {
                        if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                        if (mounted) {
                          final paymentUrl =
                              (resp['baseurl']?.toString().isNotEmpty == true)
                                  ? resp['baseurl'].toString()
                                  : _extractCashInBaseUrl(resp['body'] as String?);

                          if (paymentUrl == null || paymentUrl.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Payment URL was not returned by the server'),
                              ),
                            );
                            return;
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Topup request successful')),
                          );

                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaymentWebViewPage(url: paymentUrl),
                            ),
                          );

                          await _fetchWalletBalance();
                        }
                      } else {
                        final msg = resp['body'] ?? 'Topup failed';
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text('Topup failed: $msg')),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.vfacedarkblue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: isLoading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Topup'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateWalletBalance(String? responseBody) {
    if (responseBody == null || responseBody.isEmpty) {
      return;
    }

    try {
      final decodedResponse = jsonDecode(responseBody) as Map<String, dynamic>;
      final responseData = decodedResponse['data'] as Map<String, dynamic>?;
      final wallets = responseData?['wallet'] as List<dynamic>?;
      final firstWallet = wallets?.isNotEmpty == true
          ? wallets!.first as Map<String, dynamic>
          : null;
      final balanceValue = firstWallet?['walletBalance'];

      if (!mounted) {
        _walletBalance = _parseBalance(balanceValue);
        return;
      }

      setState(() {
        _walletBalance = _parseBalance(balanceValue);
      });
    } catch (_) {
      // Keep the existing balance if the response shape is unexpected.
    }
  }

  double _parseBalance(dynamic balanceValue) {
    if (balanceValue is num) {
      return balanceValue.toDouble();
    }

    if (balanceValue is String) {
      return double.tryParse(balanceValue) ?? _walletBalance;
    }

    return _walletBalance;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.borderGray,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingData)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primarySkyBlue,
                    ),
                  ),
                ),
              _buildFaceRegistrationCard(context),
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),
              _buildWalletCard(context),
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),
              _buildUPIIdCard(context),
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),
              _buildDefaultPaymentMethodCard(context),
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),
              _buildUPIPaymentCard(context),
              SizedBox(height: ResponsiveUtils.getPadding(context, 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primarySkyBlue.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySkyBlue.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_rounded,
                            color: AppColors.vfacedarkblue,
                            size: ResponsiveUtils.getIconSize(context, 24),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Wallet Balance',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getFontSize(context, 14),
                                color: AppColors.subtitleGray,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '₹ ${_walletBalance.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getFontSize(context, 20),
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _isRefreshingWallet ? null : _fetchWalletBalance,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primarySkyBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _isRefreshingWallet
                                ? const Padding(
                                    padding: EdgeInsets.all(7),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primarySkyBlue,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                    color: AppColors.primarySkyBlue,
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.getPadding(context, 10)),
                      ElevatedButton(
                        onPressed: _isRefreshingWallet ? null : _showTopupDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vfacedarkblue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.getPadding(context, 16),
                            vertical: ResponsiveUtils.getPadding(context, 12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Topup',
                          style: TextStyle(
                            fontSize: ResponsiveUtils.getFontSize(context, 14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaceRegistrationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primarySkyBlue, AppColors.vfacelightblue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.subtitleGray.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),

          // Logout button
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () async {
                final shouldLogout =
                    await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        title: Row(
                          children: [
                            Icon(
                              Icons.logout,
                              color: AppColors.liveRed,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            const Text('Logout'),
                          ],
                        ),
                        content: const Text(
                          'Are you sure you want to log out?',
                          style: TextStyle(fontSize: 16),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.liveRed,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Log Out',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ) ??
                    false;

                if (shouldLogout && context.mounted) {
                  await LoginSQLiteHelper.clearLoginData();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Loginscreen(),
                      ),
                    );
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: const Icon(Icons.logout, color: Colors.white, size: 20),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.face, color: Colors.white, size: 30),
                ),
                SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
                Text(
                  'Face Registration',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 24),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getPadding(context, 28)),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FaceRegistrationPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primarySkyBlue,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.getPadding(context, 24),
                      vertical: ResponsiveUtils.getPadding(context, 12),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Register Now',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 16),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUPIIdCard(BuildContext context) {
    final upiController = TextEditingController(text: _upiId);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primarySkyBlue.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySkyBlue.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.account_balance,
                          color: AppColors.vfacedarkblue,
                          size: ResponsiveUtils.getIconSize(context, 24),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Add UPI ID',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 16),
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
                  TextField(
                    controller: upiController,
                    decoration: InputDecoration(
                      hintText: 'Enter UPI ID (e.g., yourname@bank)',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: ResponsiveUtils.getFontSize(context, 14),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primarySkyBlue,
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.getPadding(context, 16),
                        vertical: ResponsiveUtils.getPadding(context, 12),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _upiId = value);
                    },
                  ),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 12)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_upiId.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('UPI ID saved: $_upiId'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primarySkyBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveUtils.getPadding(context, 12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Save UPI ID',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 14),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultPaymentMethodCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.vfacedarkblue.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.vfacedarkblue.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.payment,
                          color: AppColors.vfacedarkblue,
                          size: ResponsiveUtils.getIconSize(context, 24),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Default Payment Method',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 16),
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: Text(
                            'Wallet',
                            style: TextStyle(
                              fontSize: ResponsiveUtils.getFontSize(context, 14),
                            ),
                          ),
                          value: 'wallet',
                          groupValue: _defaultPaymentMethod,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _defaultPaymentMethod = value);
                            }
                          },
                          activeColor: AppColors.primarySkyBlue,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: Text(
                            'UPI',
                            style: TextStyle(
                              fontSize: ResponsiveUtils.getFontSize(context, 14),
                            ),
                          ),
                          value: 'upi',
                          groupValue: _defaultPaymentMethod,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _defaultPaymentMethod = value);
                            }
                          },
                          activeColor: AppColors.primarySkyBlue,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUPIPaymentCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const UPIPaymentOptionsPage()),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF9C27B0).withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF9C27B0).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.qr_code_2,
                              color: const Color(0xFF9C27B0),
                              size: ResponsiveUtils.getIconSize(context, 24),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quick Payment',
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.getFontSize(context, 14),
                                  color: AppColors.subtitleGray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Pay via UPI',
                                style: TextStyle(
                                  fontSize: ResponsiveUtils.getFontSize(context, 18),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

