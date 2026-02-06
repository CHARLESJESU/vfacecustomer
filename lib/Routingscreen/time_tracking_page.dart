import 'package:flutter/material.dart';
import '../Colorcodes/colorcode.dart';
import 'package:vface/util/responsive_utils.dart';

class TimeTrackingPage extends StatelessWidget {
  const TimeTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Time Tracking', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.getPadding(context, 20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTimeButton(
                context,
                'In Time',
                Icons.login,
                Colors.green,
                () {
                  // Handle In Time logic
                },
              ),
              SizedBox(height: ResponsiveUtils.getHeight(context) * 0.03),
              _buildTimeButton(
                context,
                'Out Time',
                Icons.logout,
                Colors.red,
                () {
                  // Handle Out Time logic
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
