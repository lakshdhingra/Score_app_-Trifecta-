class TopRankModel {
  final int rank;
  final String userName;
  final String teamName;
  final double rating;
  final String eventName;

  TopRankModel({
    required this.rank,
    required this.userName,
    required this.teamName,
    required this.rating,
    this.eventName = '',
  });

  factory TopRankModel.fromJson(Map<String, dynamic> json) {
    return TopRankModel(
      rank: json['rank'] ?? 0,
      userName: json['user_name'] ?? json['username'] ?? '',
      teamName: json['team_name'] ?? json['team'] ?? '',
      rating: (json['rating'] ?? json['score'] ?? 0).toDouble(),
      eventName: json['event_name'] ?? '',
    );
  }
}
