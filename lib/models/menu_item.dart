import 'package:flutter/widgets.dart';

class MenuItem {
  const MenuItem({
    required this.id,
    required this.label,
    this.icon,
    this.destinationBuilder,
  });

  final String id;
  final String label;
  final IconData? icon;
  final WidgetBuilder? destinationBuilder;
}
