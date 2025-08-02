import 'package:flutter/material.dart';

class AdminPanelk extends StatefulWidget {
  @override
  State<AdminPanelk> createState() => _AdminPanelkState();
}

class _AdminPanelkState extends State<AdminPanelk> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Panel'),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
    );
  }
}