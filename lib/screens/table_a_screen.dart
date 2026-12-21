import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../tabs/table_a_tab.dart';
import '../theme/app_theme.dart';

class TableAScreen extends StatelessWidget {
  final AppController controller;

  const TableAScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pal = context.pal;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'جدول الف',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ),
          body: TableATab(controller: controller),
        );
      },
    );
  }
}
