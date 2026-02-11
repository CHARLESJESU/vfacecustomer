import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:vface/Colorcodes/colorcode.dart';
import 'package:vface/Routingscreen/routingscreen.dart';
import 'package:vface/util/responsive_utils.dart';
import '../importantvariable/variables.dart';
import '../loginscreen/device_registration.dart';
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
  Database? _database;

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
      // Get active login data
      final loginData = await _getActiveLoginData();

      if (loginData != null) {
        // Load stored data into global variables
        _loadStoredDataIntoVariables(loginData);

        // Check vsid and navigate accordingly
        if (loginData['vsid'] == null || loginData['vsid'].toString().isEmpty) {
          // Navigate to login screen if vsid is null or empty
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DeviceRegistrationScreen(),
              ),
            );
          }
        } else {
          // Navigate to home screen if vsid exists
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
        // No login data found, navigate to login screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DeviceRegistrationScreen(),
            ),
          );
        }
      }
    } catch (e) {
      print('Error during splash initialization: $e');
      // On error, navigate to login screen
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

  // Initialize database
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database connection using the same database name as login screen
  Future<Database> _initDatabase() async {
    String dbPath = path.join(await getDatabasesPath(), 'hostelia_login.db');
    return await openDatabase(
      dbPath,
      version: 6, // Match the version from login screen
      // No onCreate - just connect to existing database created by login screen
    );
  }

  // Get any login data from SQLite (check if table has any records)
  Future<Map<String, dynamic>?> _getActiveLoginData() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'login_data',
        orderBy: 'id DESC', // Get latest login record
        limit: 1,
      );

      if (maps.isNotEmpty) {
        print(
          '📊 Login data found: ${maps.first['fname']} (${maps.first['mobile_number']})',
        );
        return maps.first;
      }
      print('🔍 No login data found in table');
      return null;
    } catch (e) {
      print('Error getting login data: $e');
      return null;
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
    loginmobilenumber.text = loginData['mobile_number'] ?? '';
    loginpassword.text = loginData['password'] ?? '';

    print(
      'Loaded stored data: Manager=$managerName, VMID=$vmid, vSID=$vSID, vptemplateID=$vptemplateID',
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _database?.close();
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
