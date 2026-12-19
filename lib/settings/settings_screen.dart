import 'package:flutter/material.dart';

import '../app.dart';
import '../form/wheel_field.dart';

/// App-wide settings: the Get Ready duration used by every run.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Duration? _getReady;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_getReady == null) _load();
  }

  Future<void> _load() async {
    final getReady = await AppServices.of(context).store.getReady();
    if (!mounted) return;
    setState(() => _getReady = getReady);
  }

  Future<void> _save() async {
    await AppServices.of(context).store.setGetReady(_getReady!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final getReady = _getReady;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: getReady == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SecondsField(
                  label: 'Get Ready',
                  value: getReady,
                  helperText: 'Countdown before every Workout',
                  onChanged: (picked) => setState(() => _getReady = picked),
                ),
                const SizedBox(height: 8),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
    );
  }
}
