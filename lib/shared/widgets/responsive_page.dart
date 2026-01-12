import 'package:flutter/material.dart';

class ResponsivePage extends StatelessWidget {
  final Widget child;
  const ResponsivePage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Center(
      child: Container(
        width: width < 900 ? width : 1200,
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
