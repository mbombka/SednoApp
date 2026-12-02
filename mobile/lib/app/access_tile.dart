import 'package:flutter/material.dart';

class AccessTile extends StatelessWidget {
  const AccessTile({
    required this.title,
    required this.details,
    this.summary,
    super.key,
  });

  final String title;
  final String? summary;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: summary == null ? null : Text(summary!),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: details,
    ),
  );
}
