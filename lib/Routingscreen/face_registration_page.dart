import 'package:flutter/material.dart';
import '../Colorcodes/colorcode.dart';

class FaceRegistrationPage extends StatelessWidget {
  const FaceRegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Face Registration', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: const Center(
        child: Text('Registration Screen'),
      ),
    );
  }
}
