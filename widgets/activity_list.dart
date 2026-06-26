import 'package:flutter/material.dart';

class ActivityList extends StatelessWidget {
  const ActivityList({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final item in items)
            ListTile(
              leading: const Icon(Icons.bolt),
              title: Text(item),
              subtitle: const Text('اليوم - الرياض'),
            ),
        ],
      ),
    );
  }
}
