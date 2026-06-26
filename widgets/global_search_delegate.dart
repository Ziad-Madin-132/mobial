import 'package:flutter/material.dart';

import '../models/app_section.dart';

class GlobalSearchDelegate extends SearchDelegate<void> {
  GlobalSearchDelegate(this.sections);

  final List<AppSection> sections;

  @override
  String get searchFieldLabel => 'بحث سريع في النظام';

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.close)),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_forward),
  );

  @override
  Widget buildResults(BuildContext context) => _results();

  @override
  Widget buildSuggestions(BuildContext context) => _results();

  Widget _results() {
    final filtered = sections
        .where((section) => section.title.contains(query) || query.isEmpty)
        .toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        children: [
          for (final section in filtered)
            ListTile(
              leading: Icon(section.icon),
              title: Text(section.title),
              subtitle: const Text('اضغط من القائمة الجانبية لفتح القسم'),
            ),
        ],
      ),
    );
  }
}
