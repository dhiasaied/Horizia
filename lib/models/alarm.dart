import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Alarm {
  final String id;
  final TimeOfDay time;
  final List<bool> weekdays; // [mon, tue, wed, thu, fri, sat, sun]
  final String sound;
  final bool vibration;
  final bool isEnabled;
  final int snoozeMinutes;
  final String label;
  final DateTime? lastTriggered;

  Alarm({
    required this.id,
    required this.time,
    required this.weekdays,
    required this.sound,
    required this.vibration,
    required this.isEnabled,
    required this.snoozeMinutes,
    required this.label,
    this.lastTriggered,
  });

  Alarm copyWith({
    String? id,
    TimeOfDay? time,
    List<bool>? weekdays,
    String? sound,
    bool? vibration,
    bool? isEnabled,
    int? snoozeMinutes,
    String? label,
    DateTime? lastTriggered,
  }) {
    return Alarm(
      id: id ?? this.id,
      time: time ?? this.time,
      weekdays: weekdays ?? this.weekdays,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      isEnabled: isEnabled ?? this.isEnabled,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      label: label ?? this.label,
      lastTriggered: lastTriggered ?? this.lastTriggered,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'time': '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      'weekdays': weekdays,
      'sound': sound,
      'vibration': vibration,
      'isEnabled': isEnabled,
      'snoozeMinutes': snoozeMinutes,
      'label': label,
      'lastTriggered': lastTriggered?.toIso8601String(),
    };
  }

  factory Alarm.fromJson(Map<String, dynamic> json) {
    final timeParts = json['time'].split(':');
    return Alarm(
      id: json['id'],
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
      weekdays: List<bool>.from(json['weekdays']),
      sound: json['sound'],
      vibration: json['vibration'],
      isEnabled: json['isEnabled'],
      snoozeMinutes: json['snoozeMinutes'],
      label: json['label'],
      lastTriggered: json['lastTriggered'] != null 
          ? DateTime.parse(json['lastTriggered']) 
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Alarm && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Alarm(id: $id, time: $time, label: $label, enabled: $isEnabled)';
  }
}


