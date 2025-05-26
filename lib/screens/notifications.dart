import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import '../database/supabase_service.dart';
import '../models/notificationsPreferences.dart';
import '../models/notificationType.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;
  List<NotificationType> _types = [];
  Map<String, bool> _preferences = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        print('No user ID found'); // Debug log
        return;
      }

      final types = await SupabaseService().getNotificationTypes();
      final prefs = await SupabaseService().getNotificationPreferences(userId);

      setState(() {
        _types = types;
        _preferences = {
          for (var pref in prefs) pref.notificationTypeId: pref.isOn,
        };
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading notifications: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updatePreference(String typeId, bool value) async {
    try {
      final userId =
          Provider.of<AuthProvider>(context, listen: false).user?.userID;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not logged in'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Update local state immediately for responsive UI
      setState(() {
        _preferences[typeId] = value;
      });

      // Create the preference object
      final prefs = NotificationPreferences(
        notificationTypeId: typeId,
        userId: userId,
        isOn: value,
      );

      // Update in Supabase
      await SupabaseService().updateNotificationPreference(prefs);

      // Show success message
      if (!mounted) return; // Check if the widget is still mounted
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notification preference updated'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Revert the local state if update fails
      setState(() {
        _preferences[typeId] = !value;
      });

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update preference: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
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
              ..._types.map(
                (type) => _buildSwitchTile(
                  label: type.type,
                  value: _preferences[type.id] ?? true,
                  onChanged: (val) => _updatePreference(type.id, val),
                ),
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
