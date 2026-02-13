import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vface/util/responsive_utils.dart';
import '../Colorcodes/colorcode.dart';
import '../loginscreen/loginscreen.dart';
import 'face_registration_page.dart';
import 'regularattendance.dart';
import '../API Calls/apicallsmethod.dart' as api;
import '../loginscreen/loginsqlite/sqlitecodeforlogin.dart';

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
  Map<String, dynamic>? _serviceData;
  List<dynamic>? _meetingData;

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    setState(() => _isLoadingData = true);

    try {
      await api.fetchLoginData();
      final serviceResponse = await api.servicelistingapi();

      if (mounted && serviceResponse['success'] == true) {
        setState(() => _serviceData = serviceResponse['responseData']);

        // Call meeting list API if meeting manager is enabled
        if (_serviceData?['meetingManager'] == 1) {
          final meetingResponse = await api.meetinglistapi();
          if (mounted && meetingResponse['success'] == true) {
            setState(() => _meetingData = meetingResponse['responseData']);
          }
        }
      }
    } catch (e) {
      // Handle error silently
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AppColors.borderGray,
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
                if (_serviceData?['offManAttendance'] == 1) ...[
                  SizedBox(height: ResponsiveUtils.getPadding(context, 24)),
                  _buildRegularAttendanceSection(context),
                ],
                if (_serviceData?['meetingManager'] == 1) ...[
                  SizedBox(height: ResponsiveUtils.getPadding(context, 24)),
                  _buildMeetingManagerSection(context),
                ],
                if (_serviceData?['callsheet'] == 1) ...[
                  SizedBox(height: ResponsiveUtils.getPadding(context, 24)),
                  _buildActiveCallsheetsSection(context),
                ],
              ],
            ),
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
            color: AppColors.subtitleGray,
            blurRadius: 10,
            offset: const Offset(0, 1),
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

  Widget _buildRegularAttendanceSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RegularAttendance(
              appBarTitle: 'Regular Attendance',
              attendanceTypeId: 1,
              activityId: 0,
              attendanceStatus: 0,
            ),
          ),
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

  Widget _buildMeetingManagerSection(BuildContext context) {
    // If no meeting data, show empty state
    if (_meetingData == null || _meetingData!.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            ],
          ),
          SizedBox(height: ResponsiveUtils.getPadding(context, 12)),
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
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
            child: Center(
              child: Text(
                'No active meetings',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 14),
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Get first meeting from the list
    final meeting = _meetingData!.first;
    final meetingName = meeting['meetingName'] ?? 'Unknown Meeting';
    final meetingStartTime = meeting['meetingStartTime'] ?? '';
    final totalAttendees = meeting['totalAttendees'] ?? 0;
    final meetingDateInt = meeting['meetingDate'];

    // Format date from YYYYMMDD to readable format
    String formattedDate = '';
    if (meetingDateInt != null) {
      final dateStr = meetingDateInt.toString();
      if (dateStr.length == 8) {
        final year = dateStr.substring(0, 4);
        final month = dateStr.substring(4, 6);
        final day = dateStr.substring(6, 8);
        formattedDate = '$day/$month/$year';
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header with LIVE badge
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
                color: AppColors.liveRed,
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
        GestureDetector(
          onTap: () {
            final meetingId = meeting['meetingId'] ?? 0;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RegularAttendance(
                  appBarTitle: 'Active Meeting',
                  attendanceTypeId: 2,
                  activityId: meetingId,
                  attendanceStatus: 0,
                ),
              ),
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
                  color: AppColors.primarySkyBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.groups,
                  color: AppColors.primarySkyBlue,
                  size: 24,
                ),
              ),
              title: Text(
                meetingName,
                style: TextStyle(
                  fontSize: ResponsiveUtils.getFontSize(context, 16),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              subtitle: Row(
                children: [
                  if (formattedDate.isNotEmpty) ...[
                    Icon(
                      Icons.calendar_today,
                      size: ResponsiveUtils.getIconSize(context, 14),
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 12),
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (meetingStartTime.isNotEmpty) ...[
                    Icon(
                      Icons.access_time,
                      size: ResponsiveUtils.getIconSize(context, 14),
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      meetingStartTime,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getFontSize(context, 12),
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    Icons.person,
                    size: ResponsiveUtils.getIconSize(context, 14),
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$totalAttendees',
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
        ),
      ],
    );
  }

  Widget _buildActiveCallsheetsSection(BuildContext context) {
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

        // Callsheet Card 1 - Morning Shift Handover
        _buildCallsheetCard(
          context,
          'Morning Shift Handover',
          'IN PROGRESS',
          '#4492',
          Icons.assignment,
          AppColors.primarySkyBlue,
          AppColors.primarySkyBlue,
        ),

        SizedBox(height: ResponsiveUtils.getPadding(context, 12)),

        // Callsheet Card 2 - Deep Cleaning Audit
        _buildCallsheetCard(
          context,
          'Deep Cleaning Audit',
          'PENDING',
          '#4495',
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
          MaterialPageRoute(
            builder: (context) => const RegularAttendance(
              appBarTitle: 'Callsheet',
              attendanceTypeId: 1,
              activityId: 0,
              attendanceStatus: 0,
            ),
          ),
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
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.getPadding(context, 8),
                  vertical: ResponsiveUtils.getPadding(context, 2),
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getFontSize(context, 11),
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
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
