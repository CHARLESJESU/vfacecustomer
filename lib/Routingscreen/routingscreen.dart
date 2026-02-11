import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:vface/util/responsive_utils.dart';
import '../Colorcodes/colorcode.dart';
import '../loginscreen/loginscreen.dart';
import 'face_registration_page.dart';
import 'time_tracking_page.dart';
import '../API Calls/apicallsmethod.dart' as api;

class RoutingScreen extends StatefulWidget {
  final int initialIndex;

  const RoutingScreen({super.key, this.initialIndex = 0});

  @override
  State<RoutingScreen> createState() => _RoutingScreenState();
}

class _RoutingScreenState extends State<RoutingScreen> {
  int _currentIndex = 0;

  // Professional color palette
  static const Color _backgroundColor = Colors.white;
  static const Color _navBarColor = Colors.white;
  static const Color _selectedColor = AppColors.hostelianyellow;
  static const Color _unselectedColor = AppColors.cinefoblue2;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _performLogout() async {
    try {
      // Delete login_data from SQLite database
      final databasePath = await getDatabasesPath();
      final dbPath = path.join(databasePath, 'hostelia_login.db');
      final database = await openDatabase(dbPath);

      // Delete all records from login_data table
      await database.delete('login_data');
      await database.close();

      print('Login data cleared successfully');
    } catch (e) {
      print('Error clearing login data: $e');
    }

    // Navigate to login screen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Loginscreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // If on home page, show logout confirmation
        if (_currentIndex == 0) {
          final shouldLogout =
              await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text(
                          'Log Out',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  );
                },
              ) ??
              false;

          if (shouldLogout) {
            await _performLogout();
          }
          return false;
        }
        // On other pages, allow normal back navigation
        return true;
      },
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(child: _getScreenWidget(_currentIndex)),
        // bottomNavigationBar: BottomNavigationBar(
        //   items: const [
        //     BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        //     BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: "Attendance"),
        //     BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        //     BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        //   ],
        //   currentIndex: _currentIndex,
        //   onTap: _onItemTapped,
        //   backgroundColor: _navBarColor,
        //   selectedItemColor: _selectedColor,
        //   unselectedItemColor: _unselectedColor,
        //   selectedIconTheme: IconThemeData(
        //     size: ResponsiveUtils.getIconSize(context, 26),
        //     color: AppColors.hostelianyellow,
        //   ),
        //   unselectedIconTheme: IconThemeData(
        //     size: ResponsiveUtils.getIconSize(context, 22),
        //     color: AppColors.cinefoblue2,
        //   ),
        //   selectedLabelStyle: TextStyle(
        //     fontSize: ResponsiveUtils.getFontSize(context, 12),
        //     fontWeight: FontWeight.w600,
        //     color: AppColors.hostelianyellow,
        //   ),
        //   unselectedLabelStyle: TextStyle(
        //     fontSize: ResponsiveUtils.getFontSize(context, 12),
        //     fontWeight: FontWeight.w400,
        //     color: AppColors.cinefoblue2,
        //   ),
        //   showUnselectedLabels: true,
        //   type: BottomNavigationBarType.fixed,
        //   elevation: 8,
        // ),
      ),
    );
  }

  Widget _getScreenWidget(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const AttendanceScreen();
      case 2:
        return const ProfileScreen();
      case 3:
        return const SettingsScreen();
      default:
        return const HomeScreen();
    }
  }
}

// Placeholder screens for navigation
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle,
            size: ResponsiveUtils.getIconSize(context, 80),
            color: AppColors.hostelianyellow,
          ),
          SizedBox(height: ResponsiveUtils.getHeight(context) * 0.02),
          Text(
            'Attendance',
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: AppColors.cinefoblue2,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            size: ResponsiveUtils.getIconSize(context, 80),
            color: AppColors.hostelianyellow,
          ),
          SizedBox(height: ResponsiveUtils.getHeight(context) * 0.02),
          Text(
            'Profile',
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: AppColors.cinefoblue2,
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.settings,
            size: ResponsiveUtils.getIconSize(context, 80),
            color: AppColors.hostelianyellow,
          ),
          SizedBox(height: ResponsiveUtils.getHeight(context) * 0.02),
          Text(
            'Settings',
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: AppColors.cinefoblue2,
            ),
          ),
        ],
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
  Map<String, dynamic>? _serviceData;

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    setState(() {
      _isLoadingData = true;
    });

    try {
      print('🏠 Fetching home page data...');

      // Call service listing API
      final serviceResponse = await api.servicelistingapi();

      print('✅ Service Listing API Status: ${serviceResponse['statusCode']}');

      if (mounted) {
        setState(() {
          if (serviceResponse['success'] == true) {
            _serviceData = serviceResponse['responseData'];
            print('📊 Service Data: $_serviceData');
          }
        });
      }
    } catch (e) {
      print('❌ Error fetching home data: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveUtils.getWidth(context);
    final screenHeight = ResponsiveUtils.getHeight(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: _fetchHomeData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                        AppColors.hostelianyellow,
                      ),
                    ),
                  ),
                // Face Registration Card
                _buildFaceRegistrationCard(context, screenWidth, screenHeight),

                // Regular Attendance Section
                if (_serviceData != null &&
                    _serviceData?['offManAttendance'] == 1) ...[
                  _buildRegularAttendanceSection(context, screenWidth),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 24)),
                ],

                // Active Meetings and Callsheets Section
                if (_serviceData?['meetingManager'] == 1) ...[
                  // Active Meetings Section
                  _buildActiveMeetingsSection(context, screenWidth),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 24)),

                  // Active Callsheets Section
                  _buildActiveCallsheetsSection(context, screenWidth),
                  SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaceRegistrationCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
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

          Padding(
            padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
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

                // Title
                Text(
                  'Face Registration',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 24),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: ResponsiveUtils.getPadding(context, 8)),

                // Subtitle
                SizedBox(height: ResponsiveUtils.getPadding(context, 20)),

                // Button
                ElevatedButton(
                  onPressed: () {
                    // Navigate to face registration
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FaceRegistrationPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFFF9800),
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

  Widget _buildRegularAttendanceSection(
    BuildContext context,
    double screenWidth,
  ) {
    return GestureDetector(
      onTap: () {
        // Navigate to Regular Attendance page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TimeTrackingPage()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Regular Attendance',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 16),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: ResponsiveUtils.getIconSize(context, 16),
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveMeetingsSection(BuildContext context, double screenWidth) {
    return Column(
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Meetings',
              style: TextStyle(
                fontSize: ResponsiveUtils.getFontSize(context, 18),
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.getPadding(context, 12),
                vertical: ResponsiveUtils.getPadding(context, 4),
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'LIVE',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 11),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: ResponsiveUtils.getPadding(context, 12)),

        // Meeting Card
        _buildMeetingCard(
          context,
          'Floor 1 Sync',
          '10:30 AM',
          '8 Joined',
          Icons.groups,
          const Color(0xFF5C6BC0),
        ),
      ],
    );
  }

  Widget _buildMeetingCard(
    BuildContext context,
    String title,
    String time,
    String participants,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TimeTrackingPage()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.getPadding(context, 16),
            vertical: ResponsiveUtils.getPadding(context, 8),
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 16),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          subtitle: Row(
            children: [
              Icon(
                Icons.access_time,
                size: ResponsiveUtils.getIconSize(context, 14),
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 12),
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.person,
                size: ResponsiveUtils.getIconSize(context, 14),
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                participants,
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 12),
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: ResponsiveUtils.getIconSize(context, 16),
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveCallsheetsSection(
    BuildContext context,
    double screenWidth,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Text(
          'Active Callsheets',
          style: TextStyle(
            fontSize: ResponsiveUtils.getFontSize(context, 18),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        SizedBox(height: ResponsiveUtils.getPadding(context, 12)),

        // Callsheet Cards
        _buildCallsheetCard(
          context,
          'Morning Shift Handover',
          'IN PROGRESS',
          '#4402',
          Icons.assignment,
          const Color(0xFFFF9800),
          const Color(0xFFFF9800),
        ),

        SizedBox(height: ResponsiveUtils.getPadding(context, 12)),

        _buildCallsheetCard(
          context,
          'Deep Cleaning Audit',
          'PENDING',
          '#4400',
          Icons.cleaning_services,
          Colors.grey,
          Colors.grey,
        ),
      ],
    );
  }

  Widget _buildCallsheetCard(
    BuildContext context,
    String title,
    String status,
    String id,
    IconData icon,
    Color iconColor,
    Color statusColor,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TimeTrackingPage()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.getPadding(context, 16),
            vertical: ResponsiveUtils.getPadding(context, 8),
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: ResponsiveUtils.getFontSize(context, 16),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          subtitle: Row(
            children: [
              Text(
                status,
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 12),
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'ID: $id',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 12),
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: ResponsiveUtils.getIconSize(context, 16),
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }
}

class RegularAttendancePage extends StatelessWidget {
  const RegularAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Regular Attendance',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance Records',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 18),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: ResponsiveUtils.getPadding(context, 16)),
              // Add your attendance records here
              Center(
                child: Text(
                  'No attendance records yet',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 16),
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
