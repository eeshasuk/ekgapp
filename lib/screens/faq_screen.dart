import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const List<Map<String, String>> _faqs = <Map<String, String>>[
    <String, String>{
      'question': 'What is an ECG?',
      'answer':
          'An ECG records the electrical activity that drives each heartbeat. CardioLyte presents this signal visually and summarizes common timing measurements, but it does not replace a clinician evaluation.',
    },
    <String, String>{
      'question': 'How do I take a good reading?',
      'answer':
          'Sit still, relax your shoulders, and keep each lead firmly attached to clean, dry skin. Motion and poor contact can distort the waveform and reduce signal quality.',
    },
    <String, String>{
      'question': 'When is analysis generated?',
      'answer':
          'The app computes the ECG summary after you finish a live monitoring session. Once you stop and save, the reading is analyzed and stored locally for later review.',
    },
    <String, String>{
      'question': 'What do the waveform metrics mean?',
      'answer':
          'CardioLyte reports heart rate, RR, PR, QRS, QT, and QTc values. These measurements describe cycle timing and conduction intervals commonly used when reviewing ECG traces.',
    },
    <String, String>{
      'question': 'When should I seek medical help?',
      'answer':
          'Do not rely on this app if you have chest pain, shortness of breath, fainting, or other urgent symptoms. Seek emergency care immediately in those situations.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return CardioAppScaffold(
      title: 'FAQs',
      subtitle: 'Frequently asked questions',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          ..._faqs.map(
            (Map<String, String> item) => Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                title: Text(
                  item['question']!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                children: <Widget>[
                  Text(
                    item['answer']!,
                    style: const TextStyle(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.info_rounded, color: Colors.pink),
                      SizedBox(width: 10),
                      Text(
                        'Important Notice',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'This build is intended to provide educational and workflow support. It should be reviewed with clinical oversight before being used for patient-facing decisions.',
                    style: TextStyle(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

