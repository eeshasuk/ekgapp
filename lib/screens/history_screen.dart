import 'package:flutter/material.dart';

import '../app.dart';
import '../models/ecg_models.dart';
import '../widgets/app_scaffold.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.readings,
    required this.onDeleteReading,
  });

  final List<EcgReading> readings;
  final Future<void> Function(String id) onDeleteReading;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _visibleMonth;
  String? _selectedDayKey;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    // Readings are filtered by the selected calendar date so users can revisit a specific session.
    final List<EcgReading> selectedReadings = widget.readings
        .where((EcgReading reading) => reading.dayKey == _selectedDayKey)
        .toList()
      ..sort((EcgReading a, EcgReading b) => b.recordedAt.compareTo(a.recordedAt));

    return CardioAppScaffold(
      title: 'Past Readings',
      subtitle: 'Saved locally on the device',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                          });
                        },
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            _monthLabel(_visibleMonth),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                          });
                        },
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _CalendarGrid(
                    visibleMonth: _visibleMonth,
                    highlightedDays: widget.readings.map((EcgReading reading) => reading.dayKey).toSet(),
                    selectedDayKey: _selectedDayKey,
                    onDaySelected: (String dayKey) {
                      setState(() {
                        _selectedDayKey = dayKey;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedDayKey == null)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select a highlighted date to view the readings stored for that day.',
                  style: TextStyle(height: 1.45),
                ),
              ),
            )
          else if (selectedReadings.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('No readings were saved on $_selectedDayKey.'),
              ),
            )
          else
            ...selectedReadings.map(
              (EcgReading reading) => Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${reading.recordedAt.month}/${reading.recordedAt.day}/${reading.recordedAt.year}',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(_timeLabel(reading.recordedAt)),
                              ],
                            ),
                          ),
                          Chip(label: Text(reading.rhythmLabel)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(child: Text('Heart Rate: ${reading.averageHeartRate.round()} BPM')),
                          Expanded(child: Text('Duration: ${_durationLabel(reading.durationSeconds)}')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FilledButton.tonal(
                              onPressed: () => Navigator.of(context).pushNamed(
                                AppRoutes.analysis,
                                arguments: reading,
                              ),
                              child: const Text('View Analysis'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => widget.onDeleteReading(reading.id),
                              child: const Text('Delete'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _monthLabel(DateTime month) {
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[month.month - 1]} ${month.year}';
  }

  String _timeLabel(DateTime dateTime) {
    final int hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    final String period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  String _durationLabel(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.visibleMonth,
    required this.highlightedDays,
    required this.selectedDayKey,
    required this.onDaySelected,
  });

  final DateTime visibleMonth;
  final Set<String> highlightedDays;
  final String? selectedDayKey;
  final ValueChanged<String> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final DateTime firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final DateTime lastDay = DateTime(visibleMonth.year, visibleMonth.month + 1, 0);
    final int offset = firstDay.weekday % 7;
    final int totalCells = offset + lastDay.day;

    return Column(
      children: <Widget>[
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Text('Sun'),
            Text('Mon'),
            Text('Tue'),
            Text('Wed'),
            Text('Thu'),
            Text('Fri'),
            Text('Sat'),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          itemCount: totalCells,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (BuildContext context, int index) {
            if (index < offset) {
              return const SizedBox.shrink();
            }

            final int day = index - offset + 1;
            final String dayKey =
                '${visibleMonth.year}-${visibleMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
            final bool hasReading = highlightedDays.contains(dayKey);
            final bool isSelected = selectedDayKey == dayKey;

            return InkWell(
              onTap: hasReading ? () => onDaySelected(dayKey) : null,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.pink
                      : hasReading
                          ? const Color(0xFFFFE5EF)
                          : const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$day',
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : hasReading
                            ? Colors.pink.shade700
                            : Colors.grey,
                    fontWeight: hasReading ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
