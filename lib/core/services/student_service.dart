import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../models/home_models.dart';
import '../models/package_model.dart';
import '../models/class_models.dart';

class StudentService {
  final _client = ApiClient();

  // ── Home Dashboard ───────────────────────────────────
  Future<HomeDashboardModel?> getHomeDashboard() async {
    try {
      final res = await _client.get(ApiConstants.studentHome);
      return HomeDashboardModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e, stack) {
      debugPrint('getHomeDashboard Error: $e\n$stack');
      return null;
    }
  }

  // ── Articles List ────────────────────────────────────
  Future<List<ArticleModel>> getArticles() async {
    try {
      final String hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final res = await _client.get('$hostUrl/api/artikel');
      final data = res.data['data'] as List? ?? [];
      return data.map((e) => ArticleModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error fetch articles: $e');
      return [];
    }
  }

  // ── Mentors List ─────────────────────────────────────
  Future<List<HomeMentorModel>> getMentors() async {
    try {
      final String hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final res = await _client.get('$hostUrl/api/mentor');
      final data = res.data['data'] as List? ?? [];
      return data.map((e) => HomeMentorModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error fetch mentors: $e');
      return [];
    }
  }

  // ── Class Dashboard ──────────────────────────────────
  Future<ClassDashboardModel?> getClassDashboard() async {
    try {
      final res = await _client.get(ApiConstants.studentClassDashboard);
      return ClassDashboardModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  // ── Packages List ────────────────────────────────────
  Future<List<PackageModel>> getPackages() async {
    try {
      final String hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final res = await _client.get('$hostUrl/api${ApiConstants.studentPackages}');
      final list = res.data['data'] as List? ?? [];
      return list.map((e) => PackageModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error getPackages: $e');
      return [];
    }
  }

  // ── Package Detail ───────────────────────────────────
  Future<PackageModel?> getPackageDetail(String id) async {
    try {
      final String hostUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final res = await _client.get('$hostUrl/api${ApiConstants.studentPackageDetail(id)}');
      return PackageModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error getPackageDetail: $e');
      return null;
    }
  }

  // ── Task Detail ──────────────────────────────────────
  Future<TaskModel?> getTaskDetail(String taskId) async {
    try {
      final res = await _client.get(ApiConstants.studentTaskDetail(taskId));
      return TaskModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  // ── Submit Task (multipart/form-data) ────────────────
  /// Supports both web (bytes) and mobile (filePath).
  Future<bool> submitTask(String taskId,
      {List<int>? bytes, String? filename, String? filePath}) async {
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
      final formData = FormData.fromMap({'file': mpFile});
      await _client.post(
        ApiConstants.studentTaskSubmit(taskId),
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Student Profile ──────────────────────────────────
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final res = await _client.get(ApiConstants.studentProfile);
      return res.data as Map<String, dynamic>?;
    } on DioException {
      return null;
    }
  }

  /// Update student profile. Pass [beasiswaDiampu] to update scholarship list.
  Future<bool> updateProfile({
    String? name,
    String? university,
    List<String>? beasiswaDiampu,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (university != null) body['university'] = university;
      if (beasiswaDiampu != null) body['beasiswa_diampu'] = beasiswaDiampu;

      await _client.put(ApiConstants.studentUpdateProfile, data: body);
      return true;
    } on DioException {
      return false;
    }
  }

  // ── Checkpoint Submissions ────────────────────────────

  /// Upload a file as proof for a specific checkpoint phase.
  /// Accepts [PlatformFile] which works on both web (bytes) and mobile (path).
  Future<bool> submitCheckpoint({
    required String checkpointTitle,
    required PlatformFile platformFile,
  }) async {
    try {
      MultipartFile mpFile;

      if (kIsWeb) {
        // On web: .path is unavailable — must use .bytes
        final bytes = platformFile.bytes;
        if (bytes == null) return false;
        mpFile = MultipartFile.fromBytes(bytes, filename: platformFile.name);
      } else {
        // On mobile/desktop: use file path
        final path = platformFile.path;
        if (path == null) return false;
        mpFile = await MultipartFile.fromFile(path, filename: platformFile.name);
      }

      final formData = FormData.fromMap({
        'checkpoint_title': checkpointTitle,
        'file': mpFile,
      });

      await _client.post(ApiConstants.studentCheckpointSubmit, data: formData);
      return true;
    } on DioException catch (e) {
      debugPrint('submitCheckpoint error: ${e.response?.data}');
      return false;
    }
  }

  /// Get all checkpoint submissions for the authenticated student.
  Future<List<Map<String, dynamic>>> getMyCheckpointSubmissions() async {
    try {
      final res = await _client.get(ApiConstants.studentCheckpointMySubmissions);
      final list = res.data as List? ?? [];
      return list.map((e) => e as Map<String, dynamic>).toList();
    } on DioException {
      return [];
    }
  }

  // ── Graduation & Testimonial ─────────────────────────
  /// Submit graduation proof + testimonial.
  Future<bool> submitGraduation({
    required PlatformFile proofFile,
    required int rating,
    required String content,
    required String mentorId,
  }) async {
    try {
      MultipartFile mpFile;
      if (kIsWeb && proofFile.bytes != null) {
        mpFile = MultipartFile.fromBytes(proofFile.bytes!, filename: proofFile.name);
      } else if (proofFile.path != null) {
        mpFile = await MultipartFile.fromFile(proofFile.path!, filename: proofFile.name);
      } else {
        return false;
      }

      final formData = FormData.fromMap({
        'proof_file': mpFile,
        'rating':     rating.toString(),
        'content':    content,
        'mentor_id':  mentorId,
      });

      await _client.post(ApiConstants.studentGraduation, data: formData);
      return true;
    } on DioException catch (e) {
      debugPrint('submitGraduation error: ${e.response?.data}');
      return false;
    }
  }

  /// Check if there is a pending graduation notification popup.
  Future<Map<String, dynamic>?> getGraduationNotificationStatus() async {
    try {
      final res = await _client.get(ApiConstants.studentGraduationStatus);
      return res.data as Map<String, dynamic>?;
    } on DioException {
      return null;
    }
  }

  /// Mark graduation notification as seen (dismiss popup).
  Future<void> markGraduationNotified() async {
    try {
      await _client.post(ApiConstants.studentGraduationNotified);
    } on DioException {
      // ignore
    }
  }
}
