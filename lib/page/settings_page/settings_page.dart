import 'package:flutter/material.dart';

class SettingsPageBody extends StatefulWidget {
  const SettingsPageBody({
    super.key,
    required this.title,
    required this.isMobile,
    required this.sections,
  });

  final String title;
  final bool isMobile;
  final Widget sections;

  @override
  State<SettingsPageBody> createState() => _SettingsPageBodyState();
}

class _SettingsPageBodyState extends State<SettingsPageBody> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isMobile ? AppBar(title: Text(widget.title)) : null,
      body: SafeArea(top: false, child: widget.sections),
    );
  }
}
