import '../models/user_model.dart';
import '../models/home_models.dart';

// ── Mentor Student Submission Item ────────────────────────
class MentorSubmissionItem {
  final String submissionId;
  final String taskTitle;
  final String deadlineDate;
  final String status;
  final String? fileUrl;
  final String? submittedAt;

  const MentorSubmissionItem({
    required this.submissionId,
    required this.taskTitle,
    required this.deadlineDate,
    required this.status,
    this.fileUrl,
    this.submittedAt,
  });

  factory MentorSubmissionItem.fromJson(Map<String, dynamic> json) =>
      MentorSubmissionItem(
        submissionId: json['submission_id']?.toString() ?? '',
        taskTitle: json['task_title'] ?? '',
        deadlineDate: json['deadline_date'] ?? '',
        status: json['status'] ?? 'pending',
        fileUrl: json['file_url'],
        submittedAt: json['submitted_at'],
      );
}

// ── Mentor Dashboard Peserta ──────────────────────────────
class MentorPesertaItem {
  final String studentId;
  final String name;
  final String? profilePicture;
  final String paket;
  final int progress;
  final String university;

  const MentorPesertaItem({
    required this.studentId,
    required this.name,
    this.profilePicture,
    required this.paket,
    required this.progress,
    required this.university,
  });

  factory MentorPesertaItem.fromJson(Map<String, dynamic> json) =>
      MentorPesertaItem(
        studentId: json['student_id']?.toString() ?? '',
        name: json['name'] ?? '',
        profilePicture: json['profile_picture'],
        paket: json['paket'] ?? '',
        progress: json['progress'] as int? ?? 0,
        university: json['university'] ?? '',
      );
}

// ── Mentor Dashboard Aggregate ────────────────────────────
class MentorDashboardModel {
  final UserModel mentorProfile;
  final List<UpcomingActivityModel> upcomingActivities;
  final List<MentorPesertaItem> students;

  const MentorDashboardModel({
    required this.mentorProfile,
    required this.upcomingActivities,
    required this.students,
  });

  factory MentorDashboardModel.fromJson(Map<String, dynamic> json) =>
      MentorDashboardModel(
        mentorProfile: UserModel.fromJson(
            json['mentor_profile'] as Map<String, dynamic>? ?? {}),
        upcomingActivities: (json['upcoming_activities'] as List? ?? [])
            .map((e) => UpcomingActivityModel.fromJson(e))
            .toList(),
        students: (json['students'] as List? ?? [])
            .map((e) => MentorPesertaItem.fromJson(e))
            .toList(),
      );
}
