import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/Routingscreen/routingscreen.dart';
import 'package:vface/util/responsive_utils.dart';
import '../importantvariable/variables.dart';
import '../loginscreen/device_registration.dart';
import '../loginscreen/loginscreen.dart';
import '../loginscreen/loginsqlite/sqlitecodeforlogin.dart';
import '../API Calls/apicallsmethod.dart' as api;
import '../service/update_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    // Start animation and initialization
    _startSplashSequence();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Optional: you may want to check remote-config or a flag before forcing update.
      UpdateService.checkAndPerformUpdate(context);
    });
  }

  void _startSplashSequence() async {
    // Start the animation
    _animationController.forward();

    // Wait for animation to complete (2 seconds) plus a bit more for better UX
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      _initializeSplashScreen();
    }
  }

  Future<void> _initializeSplashScreen() async {
    try {
      // First, check if device is registered
      final storedDeviceId = await LoginSQLiteHelper.getDeviceID();
      print('📱 Stored Device ID: $storedDeviceId');

      if (storedDeviceId == null || storedDeviceId.isEmpty) {
        // Device NOT registered, go to registration screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DeviceRegistrationScreen(),
            ),
          );
        }
        return;
      }

      // Refresh device config (vpid, vptemplateID etc) from server
      await api.lookupdeviceapi(storedDeviceId);

      // Device IS registered, now check if logged in
      final loginData = await LoginSQLiteHelper.getLoginData();

      if (loginData != null) {
        // Load stored data into global variables
        _loadStoredDataIntoVariables(loginData);

        // Check vsid and navigate accordingly
        if (vSID == null || vSID!.isEmpty) {
          // Device registered but session expired or vsid missing, go to login
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Loginscreen()),
            );
          }
        } else {
          // Logged in and device registered, go to home
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const RoutingScreen(initialIndex: 0),
              ),
            );
          }
        }
      } else {
        // Device registered but not logged in, go to login
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Loginscreen()),
          );
        }
      }
    } catch (e) {
      print('Error during splash initialization: $e');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DeviceRegistrationScreen(),
          ),
        );
      }
    }
  }

  // Load stored data into global variables using the new table structure
  void _loadStoredDataIntoVariables(Map<String, dynamic> loginData) {
    // Use the new table field names
    managerName = loginData['fname']; // Changed from 'manager_name' to 'fname'
    vmid = loginData['vmid'];
    vSID = loginData['vsid'];
    vpid = loginData['vpid'];
    vpoid = loginData['vpoid'];
    vbpid = loginData['vbpid'];
    vptemplateID = loginData['vptemplateID'];
    ssoGroupId = loginData['ssoGroupId'];

    // Set mobile number and password in controllers
    loginmobilenumber.text = loginData['mobileNumber'] ?? '';
    loginpassword.text = loginData['password'] ?? '';

    print(
      'Loaded stored data: Manager=$managerName, VMID=$vmid, vSID=$vSID, vptemplateID=$vptemplateID',
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cinefoblue2,
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Image.asset(
                  hostelialogo,
                  width: ResponsiveUtils.getWidth(context) * 0.4,
                  height: ResponsiveUtils.getHeight(context) * 0.2,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback if image not found
                    return Icon(
                      Icons.travel_explore,
                      size: ResponsiveUtils.getIconSize(context, 120),
                      color: Colors.grey[400],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
