import 'package:flutter/material.dart';

import '../app.dart';
import '../widgets/app_scaffold.dart';

class LeadSetupScreen extends StatefulWidget {
  const LeadSetupScreen({super.key});

  @override
  State<LeadSetupScreen> createState() => _LeadSetupScreenState();
}

class _LeadSetupScreenState extends State<LeadSetupScreen> {
  String _selectedLead = 'Lead II';

  static const Map<String, List<_LeadMarker>> _leadMarkers = <String, List<_LeadMarker>>{
    'Lead I': <_LeadMarker>[
      _LeadMarker(label: 'RA', alignment: Alignment(-0.55, -0.45), color: Color(0xFFEAB308)),
      _LeadMarker(label: 'LA', alignment: Alignment(0.55, -0.45), color: Color(0xFF22C55E)),
      _LeadMarker(label: 'RL', alignment: Alignment(-0.20, 0.82), color: Color(0xFFF43F5E)),
    ],
    'Lead II': <_LeadMarker>[
      _LeadMarker(label: 'RA', alignment: Alignment(-0.55, -0.45), color: Color(0xFFEAB308)),
      _LeadMarker(label: 'LL', alignment: Alignment(0.26, 0.82), color: Color(0xFF22C55E)),
      _LeadMarker(label: 'RL', alignment: Alignment(-0.26, 0.82), color: Color(0xFFF43F5E)),
    ],
    'Lead III': <_LeadMarker>[
      _LeadMarker(label: 'LA', alignment: Alignment(0.55, -0.45), color: Color(0xFFEAB308)),
      _LeadMarker(label: 'LL', alignment: Alignment(0.26, 0.82), color: Color(0xFF22C55E)),
      _LeadMarker(label: 'RL', alignment: Alignment(-0.26, 0.82), color: Color(0xFFF43F5E)),
    ],
    '6-Lead': <_LeadMarker>[
      _LeadMarker(label: 'RA', alignment: Alignment(-0.55, -0.45), color: Color(0xFFEAB308)),
      _LeadMarker(label: 'LA', alignment: Alignment(0.55, -0.45), color: Color(0xFF22C55E)),
      _LeadMarker(label: 'RL', alignment: Alignment(-0.26, 0.82), color: Color(0xFFF43F5E)),
      _LeadMarker(label: 'LL', alignment: Alignment(0.26, 0.82), color: Color(0xFF3B82F6)),
      _LeadMarker(label: 'V', alignment: Alignment(0.0, -0.04), color: Color(0xFF8B5CF6)),
    ],
  };

  @override
  Widget build(BuildContext context) {
    // The setup screen lets the user inspect lead placement before opening monitoring.
    final List<_LeadMarker> markers = _leadMarkers[_selectedLead]!;

    return CardioAppScaffold(
      title: 'Lead Setup',
      subtitle: 'Prepare the electrodes before monitoring',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Choose lead configuration',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedLead,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(18)),
                      ),
                    ),
                    items: _leadMarkers.keys
                        .map(
                          (String lead) => DropdownMenuItem<String>(
                            value: lead,
                            child: Text(lead),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedLead = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Placement guide',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 360,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                          width: 120,
                          height: 250,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9D9E7),
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                        Positioned(
                          top: 25,
                          child: Container(
                            width: 78,
                            height: 78,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF9D9E7),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 36,
                          top: 108,
                          child: Container(
                            width: 44,
                            height: 145,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9D9E7),
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 36,
                          top: 108,
                          child: Container(
                            width: 44,
                            height: 145,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9D9E7),
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                        ),
                        ...markers.map(
                          (_LeadMarker marker) => Align(
                            alignment: marker.alignment,
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: marker.color,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                marker.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const <Widget>[
                  Text(
                    'Before starting',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10),
                  Text('1. Clean and dry the skin before applying electrodes.'),
                  SizedBox(height: 8),
                  Text('2. Minimize movement and keep the lead wires relaxed.'),
                  SizedBox(height: 8),
                  Text('3. Confirm the module is paired before beginning the live session.'),
                  SizedBox(height: 8),
                  Text('4. Stop the reading before reviewing the automated ECG analysis.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.monitoring),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            child: const Text(
              'Start Monitoring',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadMarker {
  const _LeadMarker({
    required this.label,
    required this.alignment,
    required this.color,
  });

  final String label;
  final Alignment alignment;
  final Color color;
}
