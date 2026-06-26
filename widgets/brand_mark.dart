import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF0B3B5B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.local_car_wash, color: Color(0xFF7DE3E3)),
    );
  }
}
