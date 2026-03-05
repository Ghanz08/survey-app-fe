class DashboardStats {
  final int totalSurveys;
  final int totalUsers;
  final int surveysDraft;
  final int surveysSubmitted;
  final int surveysVerified;

  DashboardStats({
    required this.totalSurveys,
    required this.totalUsers,
    required this.surveysDraft,
    required this.surveysSubmitted,
    required this.surveysVerified,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    // Backend response structure:
    // { users: { total, admin, surveyor }, surveys: { total, submitted, draft, verified, ... } }
    final users = json['users'] as Map<String, dynamic>? ?? {};
    final surveys = json['surveys'] as Map<String, dynamic>? ?? {};

    return DashboardStats(
      totalSurveys: surveys['total'] ?? 0,
      totalUsers: users['total'] ?? 0,
      surveysDraft: surveys['draft'] ?? 0,
      surveysSubmitted: surveys['submitted'] ?? 0,
      surveysVerified: surveys['verified'] ?? 0,
    );
  }
}

class TopSurveyor {
  final int userId;
  final String name;
  final int totalSurveys;

  TopSurveyor({
    required this.userId,
    required this.name,
    required this.totalSurveys,
  });

  factory TopSurveyor.fromJson(Map<String, dynamic> json) {
    // Backend response: { id_user, username, no_hp, survey_count }
    return TopSurveyor(
      userId: json['id_user'] ?? 0,
      name: json['username'] ?? '',
      totalSurveys: int.tryParse(json['survey_count']?.toString() ?? '0') ?? 0,
    );
  }
}

class StatusDistribution {
  final String status;
  final int count;

  StatusDistribution({required this.status, required this.count});

  factory StatusDistribution.fromJson(Map<String, dynamic> json) {
    return StatusDistribution(
      status: json['status'] ?? '',
      count: json['count'] is int
          ? json['count']
          : int.tryParse(json['count']?.toString() ?? '0') ?? 0,
    );
  }
}

class MonthlyTrend {
  final String month;
  final int count;

  MonthlyTrend({required this.month, required this.count});

  factory MonthlyTrend.fromJson(Map<String, dynamic> json) {
    return MonthlyTrend(month: json['month'], count: json['count']);
  }
}
