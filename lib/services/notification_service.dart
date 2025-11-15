// lib/services/notification_service.dart
import 'dart:async';
import 'dart:io'; // detect Windows/Linux

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'reading_reminders';
  static const String _channelName = 'Reading Reminders';
  static const String _channelDesc = 'Daily reminders & progress alerts';

  // ---------------------------------------------------------------------------
  // INITIALIZE
  // ---------------------------------------------------------------------------
  static Future<void> initialize() async {
    // timezone init
    tzdata.initializeTimeZones();

    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (e) {
      tz.setLocalLocation(tz.UTC);
    }

    // Android init
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Android channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _requestPermissions();

    debugPrint("[NotificationService] initialized");

    // ❌ Windows/Linux don't support scheduling
    if (Platform.isWindows || Platform.isLinux) {
      debugPrint(
          "[NotificationService] Skipping scheduleDailyReminder on Windows/Linux");
      return;
    }

    // Schedule 8 PM notification
    await scheduleDailyReminder(hour: 20, minute: 0);
  }

  // ---------------------------------------------------------------------------
  // ANDROID PERMISSIONS
  // ---------------------------------------------------------------------------
  static Future<void> _requestPermissions() async {
    final result = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    debugPrint("[NotificationService] Permission: $result");
  }

  // ---------------------------------------------------------------------------
  // DAILY REMINDER (ANDROID ONLY)
  // ---------------------------------------------------------------------------
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Reading Reminder',
    String body = 'You have unread books — keep the streak alive! 📚',
  }) async {
    if (Platform.isWindows || Platform.isLinux) return;

    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      0,
      title,
      body,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      // ⭐ FIX: This avoids "EXACT ALARMS NOT PERMITTED"
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_reminder',
    );

    debugPrint("[NotificationService] Daily scheduled at $hour:$minute");
  }

  // ---------------------------------------------------------------------------
  // CANCEL REMINDER
  // ---------------------------------------------------------------------------
  static Future<void> cancelDailyReminder() async {
    await _plugin.cancel(0);
  }

  // ---------------------------------------------------------------------------
  // SHOW PROGRESS NOTIFICATION ON APP OPEN
  // ---------------------------------------------------------------------------
  static Future<void> showProgressOnAppOpen() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final resp = await supabase
          .from('books')
          .select('id, title, total_pages, current_page, status')
          .eq('user_id', user.id)
          .neq('status', 'completed')
          .order('created_at', ascending: false)
          .limit(20);

      if (resp.isEmpty) {
        await _showNotification(
          id: 1,
          title: 'No active reads',
          body: 'Start reading a new book today! 📚',
        );
        return;
      }

      final books = resp.cast<Map<String, dynamic>>();

      double bestProgress = -1;
      Map<String, dynamic>? bestBook;

      for (final b in books) {
        final total = b['total_pages'] ?? 0;
        final current = b['current_page'] ?? 0;

        if (total > 0) {
          final progress = current / total;
          if (progress > bestProgress) {
            bestProgress = progress;
            bestBook = b;
          }
        }
      }

      if (bestBook == null) return;

      final percent = (bestProgress * 100).toStringAsFixed(0);

      await _showNotification(
        id: 3,
        title: "Reading Progress",
        body: "You’re $percent% through \"${bestBook['title']}\" — keep going! 📖",
        payload: "progress_${bestBook['id']}",
      );
    } catch (e) {
      debugPrint("[NotificationService] Error: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // GENERIC NOTIFICATION
  // ---------------------------------------------------------------------------
  static Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      payload: payload,
    );
  }

  // ---------------------------------------------------------------------------
  // ON TAP
  // ---------------------------------------------------------------------------
  static void _onNotificationResponse(NotificationResponse response) {
    debugPrint("[NotificationService] tapped: ${response.payload}");
  }
}
