// ── Single revision entry ─────────────────────────────
class RevisionEntry {
  final String? fileUrl;
  final String? submittedAt;
  final String? feedback;

  const RevisionEntry({this.fileUrl, this.submittedAt, this.feedback});

  factory RevisionEntry.fromJson(Map<String, dynamic> json) => RevisionEntry(
        fileUrl: json['file_url'],
        submittedAt: json['submitted_at'],
        feedback: json['feedback'],
      );
}

// ── Task Submission ──────────────────────────────────────
class SubmissionModel {
  final String? id;
  final String? status; // 'pending' | 'submitted' | 'reviewed' | 'graded'
  final String? fileUrl;
  final String? submittedAt;
  final int? score;
  final String? feedback;
  final bool isCompleted;
  final List<RevisionEntry> revisionHistory;

  const SubmissionModel({
    this.id,
    this.status,
    this.fileUrl,
    this.submittedAt,
    this.score,
    this.feedback,
    this.isCompleted = false,
    this.revisionHistory = const [],
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) => SubmissionModel(
        id: json['id']?.toString(),
        status: json['status'],
        fileUrl: json['file_url'],
        submittedAt: json['submitted_at'],
        score: json['score'] as int?,
        feedback: json['feedback'],
        isCompleted: json['is_completed'] as bool? ?? false,
        revisionHistory: (json['revision_history'] as List? ?? [])
            .map((e) => RevisionEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  bool get isSubmitted => status == 'submitted' || status == 'reviewed' || status == 'graded';

  /// Returns all submissions (history + current) newest first
  /// so the carousel shows them in order.
  List<RevisionEntry> get allEntries {
    final all = <RevisionEntry>[
      // current
      RevisionEntry(fileUrl: fileUrl, submittedAt: submittedAt, feedback: feedback),
      // previous (reverse so newest first)
      ...revisionHistory.reversed,
    ];
    return all;
  }
}

// ── Task ─────────────────────────────────────────────────
class TaskModel {
  final String id;
  final String title;
  final String description;
  final String deadlineDate;
  final String? fileUrl;        // attachment uploaded by mentor (guidebook, etc.)
  final SubmissionModel? submission;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.deadlineDate,
    this.fileUrl,
    this.submission,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        deadlineDate: json['deadline_date'] ?? '',
        fileUrl: json['file_url'],
        submission: json['submission'] != null
            ? SubmissionModel.fromJson(json['submission'])
            : null,
      );

  String get formattedDeadline {
    if (deadlineDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(deadlineDate);
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return deadlineDate;
    }
  }
}

// ── Checkpoint ───────────────────────────────────────────
class CheckpointModel {
  final String id;
  final String title;
  final String scheduleDate;
  final int orderIndex;
  final bool isCompleted;

  const CheckpointModel({
    required this.id,
    required this.title,
    required this.scheduleDate,
    required this.orderIndex,
    required this.isCompleted,
  });

  factory CheckpointModel.fromJson(Map<String, dynamic> json) => CheckpointModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        scheduleDate: json['schedule_date'] ?? '',
        orderIndex: json['order_index'] as int? ?? 0,
        isCompleted: json['is_completed'] as bool? ?? false,
      );

  /// Returns formatted date or empty string if no date is available.
  String get formattedDate {
    if (scheduleDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(scheduleDate);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return scheduleDate;
    }
  }
}

// ── Mentoring Session ─────────────────────────────────────
class MentoringSessionModel {
  final String id;
  final String title;
  final String sessionDate;
  final String? link;

  const MentoringSessionModel({
    required this.id,
    required this.title,
    required this.sessionDate,
    this.link,
  });

  factory MentoringSessionModel.fromJson(Map<String, dynamic> json) =>
      MentoringSessionModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        sessionDate: json['session_date'] ?? '',
        link: json['link'],
      );

  String get formattedDate {
    if (sessionDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(sessionDate);
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return sessionDate;
    }
  }
}

// ── Document ─────────────────────────────────────────────
class DocumentModel {
  final String id;
  final String title;
  final String fileUrl;
  final String? uploadedAt;

  const DocumentModel({
    required this.id,
    required this.title,
    required this.fileUrl,
    this.uploadedAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) => DocumentModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        fileUrl: json['file_url'] ?? '',
        uploadedAt: json['uploaded_at'],
      );

  String get formattedUploadDate {
    if (uploadedAt == null) return '';
    try {
      final dt = DateTime.parse(uploadedAt!);
      const months = [
        '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return 'Diupload pada ${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return uploadedAt!;
    }
  }
}

// ── Class Dashboard Aggregate ────────────────────────────
class ClassDashboardModel {
  final int progressPercentage;
  final int fasePassed;
  final String packageTitle;
  final String packageDeadline;
  final List<CheckpointModel> checkpoints;
  final int tasksTotal;
  final int tasksCompleted;
  final List<TaskModel> tasks;
  final List<MentoringSessionModel> mentoringSessions;
  final List<DocumentModel> documents;
  final bool allCheckpointsCompleted;
  final String? mentorId;
  final String? graduationStatus;

  const ClassDashboardModel({
    required this.progressPercentage,
    required this.fasePassed,
    required this.packageTitle,
    required this.packageDeadline,
    required this.checkpoints,
    required this.tasksTotal,
    required this.tasksCompleted,
    required this.tasks,
    required this.mentoringSessions,
    required this.documents,
    this.allCheckpointsCompleted = false,
    this.mentorId,
    this.graduationStatus,
  });

  factory ClassDashboardModel.fromJson(Map<String, dynamic> json) {
    final membership = json['membership'] as Map<String, dynamic>? ?? {};
    final packageInfo = json['package_info'] as Map<String, dynamic>? ?? {};
    
    int tTotal = 0;
    int tCompleted = 0;
    
    final ts = json['tasks_summary'];
    if (ts is String) {
      final parts = ts.split('/');
      if (parts.length == 2) {
        tCompleted = int.tryParse(parts[0]) ?? 0;
        tTotal = int.tryParse(parts[1]) ?? 0;
      }
    } else if (ts is Map<String, dynamic>) {
      tTotal = ts['total'] as int? ?? 0;
      tCompleted = ts['completed'] as int? ?? 0;
    }

    return ClassDashboardModel(
      progressPercentage: membership['progress_percentage'] as int? ?? 0,
      fasePassed: membership['fase_passed'] as int? ?? 0,
      packageTitle: packageInfo['title'] ?? '',
      packageDeadline: packageInfo['deadline_date'] ?? '',
      checkpoints: (json['checkpoints'] as List? ?? [])
          .map((e) => CheckpointModel.fromJson(e))
          .toList(),
      tasksTotal: tTotal,
      tasksCompleted: tCompleted,
      tasks: (json['tasks'] as List? ?? [])
          .map((e) => TaskModel.fromJson(e))
          .toList(),
      mentoringSessions: (json['mentoring_sessions'] as List? ?? [])
          .map((e) => MentoringSessionModel.fromJson(e))
          .toList(),
      documents: (json['documents'] as List? ?? [])
          .map((e) => DocumentModel.fromJson(e))
          .toList(),
      allCheckpointsCompleted: json['all_checkpoints_completed'] as bool? ?? false,
      mentorId: json['mentor_id']?.toString(),
      graduationStatus: json['graduation_status']?.toString(),
    );
  }
}
