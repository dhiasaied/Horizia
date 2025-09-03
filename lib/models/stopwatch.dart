import 'package:flutter/foundation.dart';

class StopwatchModel {
  final String id;
  final Duration elapsedTime;
  final bool isRunning;
  final bool isPaused;
  final List<Lap> laps;
  final DateTime? startTime;
  final DateTime? lastLapTime;

  StopwatchModel({
    required this.id,
    required this.elapsedTime,
    required this.isRunning,
    required this.isPaused,
    required this.laps,
    this.startTime,
    this.lastLapTime,
  });

  StopwatchModel copyWith({
    String? id,
    Duration? elapsedTime,
    bool? isRunning,
    bool? isPaused,
    List<Lap>? laps,
    DateTime? startTime,
    DateTime? lastLapTime,
  }) {
    return StopwatchModel(
      id: id ?? this.id,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      laps: laps ?? this.laps,
      startTime: startTime ?? this.startTime,
      lastLapTime: lastLapTime ?? this.lastLapTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'elapsedTime': elapsedTime.inMilliseconds,
      'isRunning': isRunning,
      'isPaused': isPaused,
      'laps': laps.map((lap) => lap.toJson()).toList(),
      'startTime': startTime?.toIso8601String(),
      'lastLapTime': lastLapTime?.toIso8601String(),
    };
  }

  factory StopwatchModel.fromJson(Map<String, dynamic> json) {
    return StopwatchModel(
      id: json['id'],
      elapsedTime: Duration(milliseconds: json['elapsedTime']),
      isRunning: json['isRunning'],
      isPaused: json['isPaused'],
      laps: (json['laps'] as List)
          .map((lapJson) => Lap.fromJson(lapJson))
          .toList(),
      startTime: json['startTime'] != null 
          ? DateTime.parse(json['startTime']) 
          : null,
      lastLapTime: json['lastLapTime'] != null 
          ? DateTime.parse(json['lastLapTime']) 
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StopwatchModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Stopwatch(id: $id, elapsed: $elapsedTime, running: $isRunning, laps: ${laps.length})';
  }
}

class Lap {
  final int number;
  final Duration time;
  final Duration splitTime;

  Lap({
    required this.number,
    required this.time,
    required this.splitTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'time': time.inMilliseconds,
      'splitTime': splitTime.inMilliseconds,
    };
  }

  factory Lap.fromJson(Map<String, dynamic> json) {
    return Lap(
      number: json['number'],
      time: Duration(milliseconds: json['time']),
      splitTime: Duration(milliseconds: json['splitTime']),
    );
  }

  @override
  String toString() {
    return 'Lap $number: $time (split: $splitTime)';
  }
}
