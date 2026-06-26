import 'package:flutter/material.dart';

import '../utils/app_helpers.dart';
import 'app_page.dart';
import 'header_panel.dart';

class ModuleView extends StatelessWidget {
  const ModuleView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<String> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      children: [
        HeaderPanel(title: title, subtitle: subtitle),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in actions)
              FilledButton.tonalIcon(
                onPressed: () => showAppSnack(context, '$action جاهزة للتفعيل'),
                icon: const Icon(Icons.touch_app, size: 18),
                label: Text(action),
              ),
          ],
        ),
        ...children,
      ],
    );
  }
}
