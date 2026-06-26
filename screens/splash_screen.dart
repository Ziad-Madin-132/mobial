import 'dart:async';

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), widget.onFinished);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('images/Hit.jpeg', fit: BoxFit.cover),
          Container(color: const Color(0xCC071827)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.local_car_wash,
                      color: Color(0xFF00A6A6),
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'واش برو',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'نظام سعودي متكامل لإدارة المغاسل',
                    style: TextStyle(color: Color(0xFFE5F7F7), fontSize: 17),
                  ),
                  const SizedBox(height: 30),
                  const LinearProgressIndicator(
                    minHeight: 6,
                    color: Color(0xFF00A6A6),
                    backgroundColor: Color(0x55FFFFFF),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'جار تحميل بيانات التشغيل...',
                    style: TextStyle(color: Color(0xFFE6EEF5)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
