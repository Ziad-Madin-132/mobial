import 'package:flutter/material.dart';

import '../models/record_item.dart';
import '../utils/app_helpers.dart';

class DataCards extends StatelessWidget {
  const DataCards({super.key, required this.items});

  final List<RecordItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(item.title),
              subtitle: Text('${item.subtitle} • ${item.meta}'),
              trailing: Text(item.trailing),
              onTap: () => showAppSnack(context, 'تم فتح ${item.title}'),
            ),
          ),
      ],
    );
  }
}
