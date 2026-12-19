import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';

/// App-wide settings: the Get Ready duration used by every run.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _getReady;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_getReady == null) _load();
  }

  Future<void> _load() async {
    final getReady = await AppServices.of(context).store.getReady();
    if (!mounted) return;
    setState(
      () => _getReady = TextEditingController(text: '${getReady.inSeconds}'),
    );
  }

  @override
  void dispose() {
    _getReady?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final seconds = int.parse(_getReady!.text);
    await AppServices.of(context).store.setGetReady(Duration(seconds: seconds));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final getReady = _getReady;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: getReady == null
          ? const SizedBox.shrink()
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: getReady,
                    decoration: const InputDecoration(
                      labelText: 'Get Ready (s)',
                      helperText: 'Countdown before every Workout',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (text) {
                      final n = int.tryParse(text ?? '');
                      return n != null && n >= 1 ? null : 'Must be at least 1';
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _save, child: const Text('Save')),
                ],
              ),
            ),
    );
  }
}
