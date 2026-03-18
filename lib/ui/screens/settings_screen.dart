import 'package:flutter/material.dart';

import '../widgets/premium_panel.dart';
import '../widgets/screen_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _musicEnabled = true;
  bool _hapticsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      extendBodyBehindAppBar: true,
      body: ScreenBackground(
        gradientColors: const <Color>[
          Color(0xFFF7FAFF),
          Color(0xFFE9F0FB),
          Color(0xFFDCE7F7),
        ],
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 104, 20, 28),
          children: <Widget>[
            PremiumPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Tune the atmosphere.',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 0.98,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'These controls stay intentionally light for the MVP.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF687792)),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile.adaptive(
                    value: _musicEnabled,
                    onChanged: (value) => setState(() => _musicEnabled = value),
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: const Color(0xFF14233B),
                    title: const Text('Music'),
                    subtitle: const Text(
                      'Placeholder for future audio settings',
                    ),
                  ),
                  const Divider(height: 18),
                  SwitchListTile.adaptive(
                    value: _hapticsEnabled,
                    onChanged: (value) =>
                        setState(() => _hapticsEnabled = value),
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: const Color(0xFF14233B),
                    title: const Text('Haptics'),
                    subtitle: const Text(
                      'Placeholder for future tactile feedback',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumPanel(
              padding: const EdgeInsets.all(18),
              radius: 24,
              fillColor: Colors.white.withValues(alpha: 0.66),
              child: const Text(
                'TODO: Persist settings and expose reset-progress and accessibility options.',
                style: TextStyle(fontSize: 13, color: Color(0xFF75839D)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
