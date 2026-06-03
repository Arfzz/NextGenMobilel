class ArticleModel {
  final String id;
  final String title;
  final String imageUrl;
  final String? content;
  final String? publishedAt;
  final String? url;

  const ArticleModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.content,
    this.publishedAt,
    this.url,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) => ArticleModel(
        id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
        title: json['judul_artikel'] ?? json['title'] ?? '',
        imageUrl: json['thumbnail'] ?? json['image_url'] ?? '',
        content: json['content'],
        publishedAt: json['created_at'] ?? json['published_at'],
        url: json['url'],
      );
}

// ── Models untuk home dashboard aggregate ──────────────

class UpcomingActivityModel {
  final String type; // 'task' | 'mentoring'
  final String id;
  final String title;
  final String date;

  const UpcomingActivityModel({
    required this.type,
    required this.id,
    required this.title,
    required this.date,
  });

  factory UpcomingActivityModel.fromJson(Map<String, dynamic> json) =>
      UpcomingActivityModel(
        type: json['type'] ?? '',
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        date: json['date'] ?? '',
      );

  String get formattedDate {
    if (date.isEmpty) return '';
    try {
      final dt = DateTime.parse(date);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return date;
    }
  }
}

// ── User profile embedded in home response ─────────────
class HomeUserModel {
  final String id;
  final String name;
  final String? university;
  final String? profilePicture;
  final List<String> awardee;

  const HomeUserModel({
    required this.id,
    required this.name,
    this.university,
    this.profilePicture,
    this.awardee = const [],
  });

  factory HomeUserModel.fromJson(Map<String, dynamic> json) => HomeUserModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] ?? '',
        university: json['university'],
        profilePicture: json['profile_picture'],
        awardee: (json['awardee'] as List?)?.map((e) => e.toString()).toList() ?? [],
      );
}

// ── Mentor card embedded in home response ───────────────
class HomeMentorModel {
  final String id;
  final String name;
  final double ratingScore;
  final int studentsPassed;
  final String? profilePicture;
  final String? university;
  final List<String> awardee;
  final List<String> beasiswaDiampu;

  const HomeMentorModel({
    required this.id,
    required this.name,
    required this.ratingScore,
    required this.studentsPassed,
    this.profilePicture,
    this.university,
    this.awardee = const [],
    this.beasiswaDiampu = const [],
  });

  factory HomeMentorModel.fromJson(Map<String, dynamic> json) =>
      HomeMentorModel(
        id: json['id']?.toString() ?? '',
        name: json['nama_mentor'] ?? json['name'] ?? '',
        ratingScore: (json['rating'] as num?)?.toDouble() ?? (json['rating_score'] as num?)?.toDouble() ?? 5.0,
        studentsPassed: json['students_passed'] as int? ?? 0,
        profilePicture: json['profile_picture'],
        university: json['pendidikan'] ?? json['university'],
        awardee: (json['awardee'] as List?)?.map((e) => e.toString()).toList() ?? [],
        beasiswaDiampu: (json['beasiswa_diampu'] as List?)?.map((e) => e.toString()).toList() ?? [],
      );
}

class HomeDashboardModel {
  final HomeUserModel? user;
  final int globalProgress;
  final int taskCompleted;
  final int taskTotal;
  final int fasePercentage;
  final int daysLeft;
  final List<UpcomingActivityModel> upcomingActivities;
  final List<ArticleModel> articles;
  final List<dynamic> packages;
  final List<HomeMentorModel> mentors;

  const HomeDashboardModel({
    this.user,
    required this.globalProgress,
    this.taskCompleted = 0,
    this.taskTotal = 0,
    this.fasePercentage = 0,
    this.daysLeft = 0,
    required this.upcomingActivities,
    required this.articles,
    required this.packages,
    required this.mentors,
  });

  factory HomeDashboardModel.fromJson(Map<String, dynamic> json) =>
      HomeDashboardModel(
        user: json['user'] != null
            ? HomeUserModel.fromJson(json['user'] as Map<String, dynamic>)
            : null,
        globalProgress: (json['global_progress'] as num?)?.toInt() ?? 0,
        taskCompleted: (json['task_completed'] as num?)?.toInt() ?? 0,
        taskTotal: (json['task_total'] as num?)?.toInt() ?? 0,
        fasePercentage: (json['fase_percentage'] as num?)?.toInt() ?? 0,
        daysLeft: (json['days_left'] as num?)?.toInt() ?? 0,
        upcomingActivities: (json['upcoming_activities'] as List? ?? [])
            .map((e) => UpcomingActivityModel.fromJson(e))
            .toList(),
        articles: (json['articles'] as List? ?? [])
            .map((e) => ArticleModel.fromJson(e))
            .toList(),
        packages: json['packages'] as List? ?? [],
        mentors: (json['mentors'] as List? ?? [])
            .map((e) => HomeMentorModel.fromJson(e))
            .toList(),
      );
}
