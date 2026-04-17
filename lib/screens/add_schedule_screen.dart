import 'package:flutter/material.dart';
import '../models/meeting_schedule.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class AddScheduleScreen extends StatefulWidget {
  final MeetingSchedule? existingSchedule;

  const AddScheduleScreen({super.key, this.existingSchedule});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final TextEditingController _titleController = TextEditingController();
  final StorageService _storageService = StorageService();

  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String mode = 'silent';
  int alertMinutes = 10;

  // 1=Mon ... 7=Sun
  List<int> selectedWeekdays = [1, 2, 3, 4, 5];

  final List<Map<String, dynamic>> weekdayOptions = const [
    {'value': 1, 'label': 'Mon'},
    {'value': 2, 'label': 'Tue'},
    {'value': 3, 'label': 'Wed'},
    {'value': 4, 'label': 'Thu'},
    {'value': 5, 'label': 'Fri'},
    {'value': 6, 'label': 'Sat'},
    {'value': 7, 'label': 'Sun'},
  ];

  @override
  void initState() {
    super.initState();

    if (widget.existingSchedule != null) {
      final item = widget.existingSchedule!;
      _titleController.text = item.title;
      mode = item.mode;
      alertMinutes = item.alertMinutesBefore;
      selectedWeekdays = item.weekdays.isEmpty ? [1, 2, 3, 4, 5] : List<int>.from(item.weekdays);

      startTime = _parseTime(item.startTime);
      endTime = _parseTime(item.endTime);
    }
  }

  TimeOfDay? _parseTime(String time) {
    try {
      final lower = time.toLowerCase();
      final isPm = lower.contains('pm');
      final cleaned = lower.replaceAll('am', '').replaceAll('pm', '').trim();

      final parts = cleaned.split(':');
      if (parts.length != 2) return null;

      int hour = int.parse(parts[0].trim());
      final minute = int.parse(parts[1].trim());

      if (isPm && hour != 12) hour += 12;
      if (!isPm && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  DateTime _nextOccurrence(TimeOfDay timeOfDay) {
    final now = DateTime.now();

    DateTime candidate = DateTime(
      now.year,
      now.month,
      now.day,
      timeOfDay.hour,
      timeOfDay.minute,
    );

    if (selectedWeekdays.isEmpty) {
      if (!candidate.isAfter(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }

    for (int i = 0; i < 8; i++) {
      final checkDate = candidate.add(Duration(days: i));
      final weekday = checkDate.weekday; // 1=Mon ... 7=Sun
      if (selectedWeekdays.contains(weekday) && checkDate.isAfter(now)) {
        return checkDate;
      }
    }

    return candidate.add(const Duration(days: 1));
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        startTime = picked;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: endTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        endTime = picked;
      });
    }
  }

  void _toggleWeekday(int day, bool value) {
    setState(() {
      if (value) {
        if (!selectedWeekdays.contains(day)) {
          selectedWeekdays.add(day);
          selectedWeekdays.sort();
        }
      } else {
        selectedWeekdays.remove(day);
      }
    });
  }

  Future<void> _saveSchedule() async {
    final existing = await _storageService.loadSchedules();

    late MeetingSchedule savedSchedule;

    if (widget.existingSchedule == null) {
      savedSchedule = MeetingSchedule(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        startTime: startTime?.format(context) ?? '',
        endTime: endTime?.format(context) ?? '',
        weekdays: selectedWeekdays,
        mode: mode,
        alertMinutesBefore: alertMinutes,
        enabled: true,
      );
      existing.add(savedSchedule);
    } else {
      final index =
          existing.indexWhere((e) => e.id == widget.existingSchedule!.id);

      savedSchedule = widget.existingSchedule!.copyWith(
        title: _titleController.text.trim(),
        startTime: startTime?.format(context) ?? '',
        endTime: endTime?.format(context) ?? '',
        weekdays: selectedWeekdays,
        mode: mode,
        alertMinutesBefore: alertMinutes,
      );

      if (index != -1) {
        existing[index] = savedSchedule;
      }
    }

    await _storageService.saveSchedules(existing);

    final notificationId =
        int.tryParse(savedSchedule.id.substring(savedSchedule.id.length - 6)) ??
            savedSchedule.id.hashCode;

    await NotificationService.cancelNotification(notificationId);

    if (startTime != null && savedSchedule.enabled) {
      final meetingTime = _nextOccurrence(startTime!);
      final reminderTime =
          meetingTime.subtract(Duration(minutes: savedSchedule.alertMinutesBefore));

      await NotificationService.scheduleNotification(
        id: notificationId,
        title: savedSchedule.title.isEmpty
            ? 'Meeting Reminder'
            : savedSchedule.title,
        body:
            'Starts at ${savedSchedule.startTime}. Mode: ${savedSchedule.mode}.',
        scheduledTime: reminderTime,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildWeekdaySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: weekdayOptions.map((day) {
        final int value = day['value'] as int;
        final String label = day['label'] as String;

        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: selectedWeekdays.contains(value),
          onChanged: (isOn) => _toggleWeekday(value, isOn),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingSchedule != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Schedule' : 'Add Schedule'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 500,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 12,
                  color: Color(0x14000000),
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Update Meeting' : 'Create New Meeting',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 20),

                _buildSectionTitle('Meeting Title'),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Enter meeting title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _buildSectionTitle('Start Time'),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _pickStartTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      startTime == null
                          ? 'Select Start Time'
                          : 'Start Time: ${startTime!.format(context)}',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _buildSectionTitle('End Time'),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _pickEndTime,
                    icon: const Icon(Icons.access_time_filled),
                    label: Text(
                      endTime == null
                          ? 'Select End Time'
                          : 'End Time: ${endTime!.format(context)}',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _buildSectionTitle('Weekdays'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black26),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _buildWeekdaySelector(),
                ),
                const SizedBox(height: 18),

                _buildSectionTitle('Mode'),
                DropdownButtonFormField<String>(
                  initialValue: mode,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'silent', child: Text('Silent')),
                    DropdownMenuItem(
                      value: 'vibration',
                      child: Text('Vibration'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      mode = value ?? 'silent';
                    });
                  },
                ),
                const SizedBox(height: 18),

                _buildSectionTitle('Alert Before'),
                DropdownButtonFormField<int>(
                  initialValue: alertMinutes,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 5, child: Text('5 minutes')),
                    DropdownMenuItem(value: 10, child: Text('10 minutes')),
                    DropdownMenuItem(value: 15, child: Text('15 minutes')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      alertMinutes = value ?? 10;
                    });
                  },
                ),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveSchedule,
                    icon: const Icon(Icons.save),
                    label: Text(isEdit ? 'Update Schedule' : 'Save Schedule'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}