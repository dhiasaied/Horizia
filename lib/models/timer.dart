import 'package:flutter/foundation.dart';

class TimerModel {
  final String id;
  final Duration duration;
  final Duration remainingTime;
  final bool isRunning;
  final bool isPaused;
  final String label;
  final String sound;
  final bool vibration;
  final DateTime? startTime;
  final DateTime? endTime;

  TimerModel({
    required this.id,
    required this.duration,
    required this.remainingTime,
    required this.isRunning,
    required this.isPaused,
    required this.label,
    required this.sound,
    required this.vibration,
    this.startTime,
    this.endTime,
  });

  TimerModel copyWith({
    String? id,
    Duration? duration,
    Duration? remainingTime,
    bool? isRunning,
    bool? isPaused,
    String? label,
    String? sound,
    bool? vibration,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return TimerModel(
      id: id ?? this.id,
      duration: duration ?? this.duration,
      remainingTime: remainingTime ?? this.remainingTime,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      label: label ?? this.label,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'duration': duration.inSeconds,
      'remainingTime': remainingTime.inSeconds,
      'isRunning': isRunning,
      'isPaused': isPaused,
      'label': label,
      'sound': sound,
      'vibration': vibration,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  factory TimerModel.fromJson(Map<String, dynamic> json) {
    return TimerModel(
      id: json['id'],
      duration: Duration(seconds: json['duration']),
      remainingTime: Duration(seconds: json['remainingTime']),
      isRunning: json['isRunning'],
      isPaused: json['isPaused'],
      label: json['label'],
      sound: json['sound'],
      vibration: json['vibration'],
      startTime: json['startTime'] != null 
          ? DateTime.parse(json['startTime']) 
          : null,
      endTime: json['endTime'] != null 
          ? DateTime.parse(json['endTime']) 
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Timer(id: $id, label: $label, remaining: $remainingTime, running: $isRunning)';
  }
}
