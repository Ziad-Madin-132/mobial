import 'package:flutter/material.dart';

import '../utils/app_helpers.dart';

class SearchAndFilter extends StatelessWidget {
  const SearchAndFilter({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: label,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filledTonal(
          tooltip: 'فلترة البيانات',
          onPressed: () => showAppSnack(context, 'تم فتح الفلاتر'),
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }
}
