class MeetingSchedule {
  final String id;
  final String title;
  final String startTime;
  final String endTime;
  final List<int> weekdays; // 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat, 7=Sun
  final String mode;
  final int alertMinutesBefore;
  final bool enabled;

  MeetingSchedule({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.weekdays,
    required this.mode,
    required this.alertMinutesBefore,
    required this.enabled,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startTime': startTime,
      'endTime': endTime,
      'weekdays': weekdays,
      'mode': mode,
      'alertMinutesBefore': alertMinutesBefore,
      'enabled': enabled,
    };
  }

  factory MeetingSchedule.fromJson(Map<String, dynamic> json) {
    return MeetingSchedule(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      weekdays: json['weekdays'] is List
          ? List<int>.from(
              (json['weekdays'] as List).map((e) => int.tryParse('$e') ?? 0),
            ).where((e) => e >= 1 && e <= 7).toList()
          : [1, 2, 3, 4, 5],
      mode: (json['mode'] ?? 'silent').toString(),
      alertMinutesBefore:
          int.tryParse('${json['alertMinutesBefore'] ?? 10}') ?? 10,
      enabled: json['enabled'] == null ? true : json['enabled'] as bool,
    );
  }

  MeetingSchedule copyWith({
    String? id,
    String? title,
    String? startTime,
    String? endTime,
    List<int>? weekdays,
    String? mode,
    int? alertMinutesBefore,
    bool? enabled,
  }) {
    return MeetingSchedule(
      id: id ?? this.id,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      weekdays: weekdays ?? this.weekdays,
      mode: mode ?? this.mode,
      alertMinutesBefore: alertMinutesBefore ?? this.alertMinutesBefore,
      enabled: enabled ?? this.enabled,
    );
  }
}