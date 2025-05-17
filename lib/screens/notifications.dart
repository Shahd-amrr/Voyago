import 'package:flutter/material.dart';
// Your theme colors here

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _tripReminder = true;
  bool _transportationReminder = true;
  bool _offers = true;
  bool _updates = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 32,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              const SizedBox(height: 32),
              _buildSwitchTile(
                label: 'Trip Reminder',
                value: _tripReminder,
                onChanged: (val) => setState(() => _tripReminder = val),
              ),
              _buildSwitchTile(
                label: 'Transportation Reminder',
                value: _transportationReminder,
                onChanged: (val) => setState(() => _transportationReminder = val),
              ),
              _buildSwitchTile(
                label: 'Offers',
                value: _offers,
                onChanged: (val) => setState(() => _offers = val),
              ),
              _buildSwitchTile(
                label: 'Updates',
                value: _updates,
                onChanged: (val) => setState(() => _updates = val),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          Switch(
            value: value,
            activeColor: Colors.purple,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
