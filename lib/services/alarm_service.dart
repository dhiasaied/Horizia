import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/alarm.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final List<Alarm> _alarms = [];
  Timer? _checkTimer;

  Future<void> initialize() async {
    tz.initializeTimeZones();
    
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
    
    // Créer le canal de notification pour Android
    await _createNotificationChannel();
    
    // Start periodic alarm checking
    _startAlarmCheck();
  }

  Future<void> _createNotificationChannel() async {
    const androidChannel = AndroidNotificationChannel(
      'alarm_channel',
      'Alarms',
      description: 'Alarm notifications',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('default_alarm'),
    );
    
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  void _startAlarmCheck() {
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkAlarms();
    });
  }

  void _checkAlarms() {
    final now = DateTime.now();
    for (final alarm in _alarms) {
      if (alarm.isEnabled && _shouldTriggerAlarm(alarm, now)) {
        _triggerAlarm(alarm);
      }
    }
  }

  bool _shouldTriggerAlarm(Alarm alarm, DateTime now) {
    if (!alarm.isEnabled) return false;
    
    final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
    if (alarm.time.hour != currentTime.hour || alarm.time.minute != currentTime.minute) {
      return false;
    }

    // Check weekdays
          final weekday = now.weekday - 1; // 0 = Monday, 6 = Sunday
    if (!alarm.weekdays[weekday]) return false;

    // Avoid multiple triggers
    if (alarm.lastTriggered != null) {
      final lastTriggered = alarm.lastTriggered!;
      if (now.difference(lastTriggered).inMinutes < 1) {
        return false;
      }
    }

    return true;
  }

  Future<void> _triggerAlarm(Alarm alarm) async {
    // Play sound
    await _playAlarmSound(alarm.sound);
    
    // Activate vibration
    if (alarm.vibration) {
      await _triggerVibration();
    }

    // Show notification
    await _showAlarmNotification(alarm);

    // Update trigger timestamp
    final updatedAlarm = alarm.copyWith(lastTriggered: DateTime.now());
    _updateAlarm(updatedAlarm);
  }

  void _updateAlarm(Alarm updatedAlarm) {
    final index = _alarms.indexWhere((alarm) => alarm.id == updatedAlarm.id);
    if (index != -1) {
      _alarms[index] = updatedAlarm;
    }
  }

  Future<void> _playAlarmSound(String sound) async {
    // Audio playback implementation
    // Use audioplayers package
  }

  Future<void> _triggerVibration() async {
    // Vibration implementation
    // Use vibration package
  }

  Future<void> _showAlarmNotification(Alarm alarm) async {
    const androidDetails = AndroidNotificationDetails(
      'alarm_channel',
      'Alarms',
      channelDescription: 'Alarm notifications',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('default_alarm'),
    );
    
    const iosDetails = DarwinNotificationDetails(
      sound: 'default_alarm.mp3',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      alarm.id.hashCode,
      alarm.label.isNotEmpty ? alarm.label : 'Alarm',
      'It\'s ${alarm.time}',
      details,
    );
  }



  Future<void> addAlarm(Alarm alarm) async {
    _alarms.add(alarm);
    await _scheduleAlarm(alarm);
    await _saveAlarms();
  }

  Future<void> updateAlarm(Alarm alarm) async {
    final index = _alarms.indexWhere((a) => a.id == alarm.id);
    if (index != -1) {
      _alarms[index] = alarm;
      await _scheduleAlarm(alarm);
      await _saveAlarms();
    }
  }

  Future<void> deleteAlarm(String id) async {
    _alarms.removeWhere((alarm) => alarm.id == id);
    await _cancelAlarm(id);
    await _saveAlarms();
  }

  Future<void> toggleAlarm(String id) async {
    final index = _alarms.indexWhere((alarm) => alarm.id == id);
    if (index != -1) {
      final alarm = _alarms[index];
      final updatedAlarm = alarm.copyWith(isEnabled: !alarm.isEnabled);
      _alarms[index] = updatedAlarm;
      
      if (updatedAlarm.isEnabled) {
        await _scheduleAlarm(updatedAlarm);
      } else {
        await _cancelAlarm(id);
      }
      
      await _saveAlarms();
    }
  }

  Future<void> _scheduleAlarm(Alarm alarm) async {
    if (!alarm.isEnabled) return;

    for (int i = 0; i < 7; i++) {
      if (alarm.weekdays[i]) {
        final nextAlarmTime = _getNextAlarmTime(alarm, i);
        if (nextAlarmTime != null) {
          // Generate a unique int ID for the notification
          final notificationId = alarm.id.hashCode + i;
          await _notifications.zonedSchedule(
            notificationId,
            alarm.label.isNotEmpty ? alarm.label : 'Alarm',
            'It\'s ${alarm.time}',
            tz.TZDateTime.from(nextAlarmTime, tz.local),
            const NotificationDetails(),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    }
  }

  DateTime? _getNextAlarmTime(Alarm alarm, int weekday) {
    final now = DateTime.now();
    final today = now.weekday - 1;
    
    int daysUntilAlarm = (weekday - today) % 7;
    if (daysUntilAlarm == 0) {
      // Same day, check if time has passed
      final alarmTime = DateTime(
        now.year,
        now.month,
        now.day,
        alarm.time.hour,
        alarm.time.minute,
      );
      
      if (alarmTime.isBefore(now)) {
        daysUntilAlarm = 7; // Next week
      }
    }
    
    if (daysUntilAlarm > 0) {
      return DateTime(
        now.year,
        now.month,
        now.day + daysUntilAlarm,
        alarm.time.hour,
        alarm.time.minute,
      );
    }
    
    return null;
  }

  Future<void> _cancelAlarm(String id) async {
    for (int i = 0; i < 7; i++) {
      // Generate the same unique int ID used in scheduling
      final notificationId = id.hashCode + i;
      await _notifications.cancel(notificationId);
    }
  }

  List<Alarm> getAlarms() => List.unmodifiable(_alarms);

  Future<void> _saveAlarms() async {
    // Save implementation
    // Use SharedPreferences or SQLite
  }

  Future<void> loadAlarms() async {
    // Load implementation
    // Use SharedPreferences or SQLite
  }

  void dispose() {
    _checkTimer?.cancel();
  }
}
