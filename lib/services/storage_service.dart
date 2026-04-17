import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meeting_schedule.dart';

class StorageService {
  static const String schedulesKey = 'meeting_schedules';

  Future<void> saveSchedules(List<MeetingSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      schedules.map((schedule) => schedule.toJson()).toList(),
    );

    await prefs.setString(schedulesKey, jsonString);
  }

  Future<List<MeetingSchedule>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();

    final String? jsonString = prefs.getString(schedulesKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);

    return decoded
        .map((item) => MeetingSchedule.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}