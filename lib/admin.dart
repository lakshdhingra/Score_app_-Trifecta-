// Complete Admin Page for Flutter - Copy this full code to integrate with your backend
// Add to pubspec.yaml: http: ^1.2.1, flutter_spinkit: ^5.2.1
// Replace BASE_URL with your actual backend URL
// Assumes backend APIs return JSON with top 3 rankings for each track

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_spinkit/flutter_spinkit.dart';

const String BASE_URL =
    'https://your-backend-url.com/api'; // Replace with your backend

class TopRankModel {
  final int rank;
  final String userName;
  final String teamName;
  final double rating;

  TopRankModel(
      {required this.rank,
      required this.userName,
      required this.teamName,
      required this.rating});

  factory TopRankModel.fromJson(Map<String, dynamic> json) {
    return TopRankModel(
      rank: json['rank'] ?? 0,
      userName: json['user_name'] ?? '',
      teamName: json['team_name'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Future<List<TopRankModel>>? rtcFuture;
  Future<List<TopRankModel>>? hackathonFuture;
  Future<List<TopRankModel>>? pitchwaveFuture;

  @override
  void initState() {
    super.initState();
    rtcFuture = fetchTop3('rtc');
    hackathonFuture = fetchTop3('hackathon');
    pitchwaveFuture = fetchTop3('pitchwave');
  }

  Future<List<TopRankModel>> fetchTop3(String track) async {
    final response = await http.get(
      Uri.parse('$BASE_URL/admin/top3/$track'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => TopRankModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load top 3 for $track');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard - Top 3 Rankings'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 3 Rankings by Track',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            _buildTrackSection('RTC', rtcFuture!),
            SizedBox(height: 20),
            _buildTrackSection('Hackathon', hackathonFuture!),
            SizedBox(height: 20),
            _buildTrackSection('Pitchwave', pitchwaveFuture!),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackSection(
      String trackName, Future<List<TopRankModel>> future) {
    return FutureBuilder<List<TopRankModel>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SpinKitWave(color: Colors.indigo, size: 50);
        } else if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Error loading $trackName data: ${snapshot.error}'),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No data available for $trackName'),
            ),
          );
        }

        final top3 = snapshot.data!;
        return Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$trackName Top 3',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                ...top3.asMap().entries.map((entry) {
                  int index = entry.key;
                  TopRankModel rank = entry.value;
                  Color bgColor = _getRankColor(index);
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bgColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: bgColor, width: 2),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: bgColor,
                          child: Text('${rank.rank}',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rank.userName,
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600)),
                              Text('Team: ${rank.teamName}',
                                  style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                        Text('Rating: ${rank.rating.toStringAsFixed(1)}',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // Gold
      case 1:
        return Colors.grey[400]!; // Silver
      case 2:
        return Colors.brown[400]!; // Bronze
      default:
        return Colors.blue;
    }
  }
}
