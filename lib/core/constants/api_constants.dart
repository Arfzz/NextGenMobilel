import 'package:flutter/foundation.dart' show kIsWeb;

/// Centralized API constants.
/// Ganti [baseUrl] sesuai environment:
///   - Android Emulator : `http://10.0.2.2:8000/api/v1`
///   - Browser (Web)    : `http://127.0.0.1:8000/api/v1`
///   - Perangkat fisik  : `http://IP_LAN_LAPTOP:8000/api/v1`
class ApiConstants {
  static const String baseUrl = kIsWeb
      ? 'http://127.0.0.1:8000/api/v1'
      : 'http://10.0.2.2:8000/api/v1';

  // Auth
  static const String login    = '/auth/login';
  static const String register = '/auth/register';
  static const String me       = '/auth/me';
  static const String logout   = '/auth/logout';

  // Calendar
  static const String calendar       = '/calendar';       // student
  static const String mentorCalendar = '/mentor/calendar'; // mentor

  // Chat — legacy (private messages)
  static const String conversations      = '/chat/conversations';
  static String conversation(String uid) => '/chat/conversations/$uid';

  // Chat Rooms — new group + private room system
  static const String chatRooms                              = '/chat/rooms';
  static String chatOpenPrivate(String targetUserId)         => '/chat/rooms/private/$targetUserId';
  static String chatRoomMessages(String roomId)              => '/chat/rooms/$roomId/messages';
  static String chatRoomSend(String roomId)                  => '/chat/rooms/$roomId/messages';

  // Student
  static const String studentHome           = '/student/home';
  static const String studentClassDashboard = '/student/my-class-dashboard';
  // Packages (legacy)
  static const String studentPackages       = '/paket-beasiswa';
  static String studentPackageDetail(String id) => '/paket-beasiswa/$id';
  static String studentTaskDetail(String id)    => '/student/tasks/$id';
  static String studentTaskSubmit(String id)    => '/student/tasks/$id/submit';
  static const String studentProfile            = '/student/profile';
  static const String studentUpdateProfile      = '/student/profile';

  // Student — Graduation & Testimonial
  static const String studentGraduation          = '/student/graduation';
  static const String studentGraduationStatus    = '/student/graduation/status';
  static const String studentGraduationNotified  = '/student/graduation/mark-notified';

  // Mentor — Dashboard
  static const String mentorDashboard = '/mentor/dashboard';

  // Mentor — Profile
  static const String mentorProfile       = '/mentor/profile';
  static const String mentorUpdateProfile = '/mentor/profile';

  // Mentor — Classes
  static const String mentorClasses = '/mentor/classes';
  static String mentorClassContent(String classId)  => '/mentor/classes/$classId/content';
  static String mentorClassStudents(String classId) => '/mentor/classes/$classId/students';

  // Mentor — Students
  static String mentorStudentProgress(String studentId)    => '/mentor/students/$studentId/progress';
  static String mentorStudentSubmissions(String studentId) => '/mentor/students/$studentId/submissions';

  // Mentor — Submissions
  static String mentorGradeSubmission(String submissionId)    => '/mentor/submissions/$submissionId/grade';
  static String mentorReviewSubmission(String submissionId)   => '/mentor/submissions/$submissionId/review';
  static String mentorCompleteSubmission(String submissionId) => '/mentor/submissions/$submissionId/complete';
  static String mentorTaskSubmissions(String taskId)          => '/mentor/tasks/$taskId/submissions';

  // Mentor — Tasks CRUD
  static String mentorCreateTask(String classId)  => '/mentor/classes/$classId/tasks';
  static String mentorUpdateTask(String taskId)   => '/mentor/tasks/$taskId';
  static String mentorDeleteTask(String taskId)   => '/mentor/tasks/$taskId';

  // Mentor — Mentoring CRUD
  static String mentorCreateMentoring(String classId)  => '/mentor/classes/$classId/mentoring';
  static String mentorUpdateMentoring(String sessionId) => '/mentor/mentoring/$sessionId';
  static String mentorDeleteMentoring(String sessionId) => '/mentor/mentoring/$sessionId';

  // Mentor — Documents CRUD
  static String mentorUploadDocument(String classId)    => '/mentor/classes/$classId/documents';
  static String mentorUpdateDocument(String documentId) => '/mentor/documents/$documentId';
  static String mentorDeleteDocument(String documentId) => '/mentor/documents/$documentId';

  // Mentor — Checkpoints
  static String mentorCreateCheckpoint(String classId)            => '/mentor/classes/$classId/checkpoints';
  static String mentorStudentCheckpoints(String studentId)        => '/mentor/students/$studentId/checkpoints';
  static String mentorStudentGraduationStatus(String studentId)  => '/mentor/students/$studentId/graduation-status';

  // Student — Checkpoint Submissions
  static const String studentCheckpointSubmit        = '/student/checkpoints/submit';
  static const String studentCheckpointMySubmissions  = '/student/checkpoints/my-submissions';

  // File Serving — bypasses symlink issue (route is outside /api/v1 prefix)
  static String fileServeUrl(String storagePath) {
    final base = baseUrl.replaceAll('/api/v1', '');
    final cleanPath = storagePath.replaceAll(RegExp(r'^/+'), '');
    return '$base/api/v1/files/serve?path=$cleanPath';
  }

  /// Extract the storage-relative path from a full file_url.
  /// e.g. "http://localhost/storage/checkpoint_submissions/uuid.pdf"
  ///   → "checkpoint_submissions/uuid.pdf"
  static String extractStoragePath(String fileUrl) {
    final marker = '/storage/';
    final idx = fileUrl.indexOf(marker);
    if (idx == -1) return fileUrl; // already a relative path or unknown format
    return fileUrl.substring(idx + marker.length);
  }
}
