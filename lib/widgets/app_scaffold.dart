import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/app_theme.dart';

class CardioAppScaffold extends StatelessWidget {
  const CardioAppScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.actions = const <Widget>[],
    this.leading,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blush,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 78,
        titleSpacing: 20,
        title: Row(
          children: <Widget>[
            leading ??
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: AppTheme.navy,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          ...actions,
          IconButton(
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.landing,
              (Route<dynamic> route) => false,
            ),
            icon: const Icon(Icons.home_rounded, color: AppTheme.blushStrong),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: body,
      ),
    );
  }
}

