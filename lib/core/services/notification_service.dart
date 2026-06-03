import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String time;
  final bool isRead;
  final String type;
  final String? referenceId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
    required this.type,
    this.referenceId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id:          json['id']?.toString() ?? '',
        title:       json['title'] ?? '',
        body:        json['body'] ?? '',
        time:        json['time'] ?? '',
        isRead:      json['is_read'] as bool? ?? false,
        type:        json['type'] ?? '',
        referenceId: json['reference_id']?.toString(),
      );

  /// Format ISO time ke "HH.mm - DD Bulan YYYY"
  String get formattedTime {
    if (time.isEmpty) return '';
    try {
      final dt = DateTime.parse(time).toLocal();
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
      ];
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h.$m · ${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return time;
    }
  }

  // Type-based icon & accent color for UI
  ({IconData icon, Color color}) get typeStyle {
    switch (type) {
      case 'new_chat':        return (icon: Icons.chat_bubble_outline_rounded, color: const Color(0xFF2196F3));
      case 'new_task':        return (icon: Icons.assignment_outlined,          color: const Color(0xFF016178));
      case 'task_deadline':   return (icon: Icons.timer_outlined,               color: const Color(0xFFF57C00));
      case 'task_graded':     return (icon: Icons.grading_outlined,             color: const Color(0xFF43A047));
      case 'task_submitted':  return (icon: Icons.upload_file_outlined,         color: const Color(0xFF7B1FA2));
      case 'new_mentoring':   return (icon: Icons.calendar_month_outlined,      color: const Color(0xFF0288D1));
      case 'checkpoint_in':   return (icon: Icons.flag_outlined,                color: const Color(0xFF5E35B1));
      case 'checkpoint_ok':   return (icon: Icons.check_circle_outline_rounded, color: const Color(0xFF43A047));
      case 'graduation_in':   return (icon: Icons.school_outlined,              color: const Color(0xFF1565C0));
      case 'graduation_result':return(icon: Icons.workspace_premium_outlined,   color: const Color(0xFFFFB300));
      case 'new_testimonial': return (icon: Icons.star_outline_rounded,         color: const Color(0xFFF57C00));
      default:                return (icon: Icons.notifications_outlined,       color: const Color(0xFF016178));
    }
  }
}

class MentorClassModel {
  final String classId;
  final String packageTitle;
  final int totalStudents;
  final int activeTasks;
  final String? gambar;

  const MentorClassModel({
    required this.classId,
    required this.packageTitle,
    required this.totalStudents,
    required this.activeTasks,
    this.gambar,
  });

  factory MentorClassModel.fromJson(Map<String, dynamic> json) =>
      MentorClassModel(
        classId: json['class_id']?.toString() ?? '',
        packageTitle: json['package_title'] ?? '',
        totalStudents: json['total_students'] as int? ?? 0,
        activeTasks: json['active_tasks'] as int? ?? 0,
        gambar: json['gambar'],
      );
}

class NotificationService {
  final _client = ApiClient();

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final res = await _client.get('/notifications');
      final list = res.data as List? ?? [];
      return list.map((e) => NotificationModel.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  Future<bool> markRead(String id) async {
    try {
      await _client.post('/notifications/$id/read');
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> markAllRead() async {
    try {
      await _client.post('/notifications/read-all');
      return true;
    } on DioException {
      return false;
    }
  }
}
