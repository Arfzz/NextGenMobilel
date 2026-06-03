import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../models/mentor_models.dart';
import '../services/notification_service.dart'; // MentorClassModel

class MentorService {
  final _client = ApiClient();

  // ── Mentor Dashboard ─────────────────────────────────
  Future<MentorDashboardModel?> getDashboard() async {
    try {
      final res = await _client.get(ApiConstants.mentorDashboard);
      return MentorDashboardModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  // ── Classes List ─────────────────────────────────────
  Future<List<MentorClassModel>> getClasses() async {
    try {
      final res  = await _client.get(ApiConstants.mentorClasses);
      final list = res.data as List? ?? [];
      return list.map((e) => MentorClassModel.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  // ── Class Content (tasks + mentoring + documents) ────
  Future<Map<String, dynamic>?> getClassContent(String classId) async {
    try {
      final res = await _client.get(ApiConstants.mentorClassContent(classId));
      return res.data as Map<String, dynamic>?;
    } on DioException {
      return null;
    }
  }

  // ── Class Students ────────────────────────────────────
  Future<List<Map<String, dynamic>>> getClassStudents(String classId) async {
    try {
      final res  = await _client.get(ApiConstants.mentorClassStudents(classId));
      return List<Map<String, dynamic>>.from(res.data as List? ?? []);
    } on DioException {
      return [];
    }
  }

  // ── Student Progress Detail ───────────────────────────
  Future<Map<String, dynamic>?> getStudentProgress(String studentId) async {
    try {
      final res = await _client.get(ApiConstants.mentorStudentProgress(studentId));
      return res.data as Map<String, dynamic>?;
    } on DioException {
      return null;
    }
  }

  // ── Student Submissions ───────────────────────────────
  Future<List<MentorSubmissionItem>> getStudentSubmissions(String studentId) async {
    try {
      final res  = await _client.get(ApiConstants.mentorStudentSubmissions(studentId));
      final list = res.data as List? ?? [];
      return list.map((e) => MentorSubmissionItem.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  // ── Task Submissions (per task) ───────────────────────
  Future<List<Map<String, dynamic>>> getTaskSubmissions(String taskId) async {
    try {
      final res = await _client.get(ApiConstants.mentorTaskSubmissions(taskId));
      return List<Map<String, dynamic>>.from(res.data as List? ?? []);
    } on DioException {
      return [];
    }
  }

  // ── Review Submission (send ulasan, student can revise) ──
  Future<bool> reviewSubmission(String submissionId, String feedback) async {
    try {
      await _client.post(
        ApiConstants.mentorReviewSubmission(submissionId),
        data: {'feedback': feedback},
      );
      return true;
    } on DioException catch (e) {
      debugPrint('reviewSubmission error: ${e.response?.data}');
      return false;
    }
  }

  // ── Complete Submission (tandai selesai) ──────────────
  Future<bool> completeSubmission(String submissionId) async {
    try {
      await _client.post(ApiConstants.mentorCompleteSubmission(submissionId));
      return true;
    } on DioException catch (e) {
      debugPrint('completeSubmission error: ${e.response?.data}');
      return false;
    }
  }

  // ── Grade (legacy alias) ──────────────────────────────
  Future<bool> gradeSubmission(String submissionId, int score, String feedback) async {
    return reviewSubmission(submissionId, feedback);
  }

  // ── Task CRUD ─────────────────────────────────────────
  /// Create a task with optional file attachment (guidebook, example essay, etc.)
  Future<bool> createTask(
    String classId, {
    required String title,
    required String description,
    required String deadlineDate,
    PlatformFile? attachmentFile,
  }) async {
    try {
      MultipartFile? mpFile;
      if (attachmentFile != null) {
        if (kIsWeb) {
          final bytes = attachmentFile.bytes;
          if (bytes != null) {
            mpFile = MultipartFile.fromBytes(bytes, filename: attachmentFile.name);
          }
        } else {
          final path = attachmentFile.path;
          if (path != null) {
            mpFile = await MultipartFile.fromFile(path, filename: attachmentFile.name);
          }
        }
      }

      final formData = FormData.fromMap({
        'title': title,
        'description': description,
        'deadline_date': deadlineDate,
        if (mpFile != null) 'file': mpFile,
      });

      await _client.post(ApiConstants.mentorCreateTask(classId), data: formData);
      return true;
    } on DioException catch (e) {
      debugPrint('createTask error: ${e.response?.data}');
      return false;
    }
  }

  Future<bool> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      await _client.put(ApiConstants.mentorUpdateTask(taskId), data: data);
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _client.delete(ApiConstants.mentorDeleteTask(taskId));
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Mentoring CRUD ────────────────────────────────────
  Future<bool> createMentoring(String classId, Map<String, dynamic> data) async {
    try {
      await _client.post(ApiConstants.mentorCreateMentoring(classId), data: data);
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> updateMentoring(String sessionId, Map<String, dynamic> data) async {
    try {
      await _client.put(ApiConstants.mentorUpdateMentoring(sessionId), data: data);
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> deleteMentoring(String sessionId) async {
    try {
      await _client.delete(ApiConstants.mentorDeleteMentoring(sessionId));
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Document CRUD ─────────────────────────────────────
  /// Upload document (Web: gunakan bytes dari file_picker; Mobile: path)
  Future<bool> uploadDocument(String classId, String title,
      {String? filePath, List<int>? bytes, String? filename}) async {
    try {
      MultipartFile mpFile;
      if (bytes != null && filename != null) {
        mpFile = MultipartFile.fromBytes(bytes, filename: filename);
      } else if (filePath != null) {
        mpFile = await MultipartFile.fromFile(filePath,
            filename: filePath.split('/').last);
      } else {
        return false;
      }
      final formData = FormData.fromMap({'title': title, 'file': mpFile});
      await _client.post(
        ApiConstants.mentorUploadDocument(classId),
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> updateDocument(String documentId, String newTitle) async {
    try {
      await _client.put(
        ApiConstants.mentorUpdateDocument(documentId),
        data: {'title': newTitle},
      );
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> deleteDocument(String documentId) async {
    try {
      await _client.delete(ApiConstants.mentorDeleteDocument(documentId));
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Create Checkpoint ────────────────────────────────
  Future<bool> createCheckpoint(String classId, Map<String, dynamic> data) async {
    try {
      await _client.post(ApiConstants.mentorCreateCheckpoint(classId), data: data);
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Student Checkpoint Submissions ───────────────────
  /// Get all fase checkpoints for a student enriched with submission info.
  Future<List<Map<String, dynamic>>> getStudentCheckpoints(String studentId) async {
    try {
      final res = await _client.get(ApiConstants.mentorStudentCheckpoints(studentId));
      final data = res.data as Map<String, dynamic>?;
      final list = data?['checkpoints'] as List? ?? [];
      return list.map((e) => e as Map<String, dynamic>).toList();
    } on DioException catch (e) {
      debugPrint('getStudentCheckpoints error: ${e.response?.data}');
      return [];
    }
  }
  // ── Profile ──────────────────────────────────────────
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final res = await _client.get(ApiConstants.mentorProfile);
      return res.data as Map<String, dynamic>?;
    } on DioException {
      return null;
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? university,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (university != null) body['university'] = university;

      await _client.put(ApiConstants.mentorUpdateProfile, data: body);
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Student Graduation Status ─────────────────────────
  Future<bool> setStudentGraduationStatus({
    required String studentId,
    required String status, // 'lulus' or 'gagal'
  }) async {
    try {
      await _client.post(
        ApiConstants.mentorStudentGraduationStatus(studentId),
        data: {'status': status},
      );
      return true;
    } on DioException catch (e) {
      debugPrint('setStudentGraduationStatus error: ${e.response?.data}');
      return false;
    }
  }
}
