// ignore_for_file: constant_identifier_names

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../models.dart';

const String BASE_URL =
    'https://lebidrffnveqmdtvtzpf.supabase.co'; // supabase backend URL
const String SUPABASE_ANON_KEY =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxlYmlkcmZmbnZlcW1kdHZ0enBmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc1MDc0OTUsImV4cCI6MjA4MzA4MzQ5NX0.Hmi9EOHhfndkbh0DMVOaBag6UbmxWqQSSocfZ7HfawM';

class AdminPage extends StatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Future<Map<String, List<TopRankModel>>>? rankingsFuture;
  bool isRefreshing = false;

  @override
  void initState() {
    super.initState();
    loadRankings();
  }

  Future<void> loadRankings() async {
    setState(() {
      rankingsFuture = fetchAllTop3();
    });
  }

  Future<Map<String, List<TopRankModel>>> fetchAllTop3() async {
    Map<String, List<TopRankModel>> results = {};

    List<String> tracks = ['rtc', 'hackathon', 'pitchwave'];

    for (String track in tracks) {
      try {
        final response = await http.get(
          Uri.parse('$BASE_URL/admin/top3/$track'),
          headers: {'Content-Type': 'application/json'},
        ).timeout(Duration(seconds: 10));

        if (response.statusCode == 200) {
          List<dynamic> data = json.decode(response.body);
          results[track] =
              data.map((json) => TopRankModel.fromJson(json)).toList();
        } else {
          results[track] = [];
        }
      } catch (e) {
        results[track] = [];
      }
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () async {
              setState(() => isRefreshing = true);
              await loadRankings();
              setState(() => isRefreshing = false);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await loadRankings();
        },
        child: FutureBuilder<Map<String, List<TopRankModel>>>(
          future: rankingsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: SpinKitDoubleBounce(color: Colors.indigo, size: 50));
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    SizedBox(height: 16),
                    Text('Failed to load rankings',
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: loadRankings,
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final data = snapshot.data!;
            return SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Top 3 Rankings by Track (${DateTime.now().toString().split(' ')[0]})',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 24),

                  // RTC Track
                  _buildTrackCard('RTC', data['rtc'] ?? []),

                  SizedBox(height: 20),

                  // Hackathon Track
                  _buildTrackCard('Hackathon', data['hackathon'] ?? []),

                  SizedBox(height: 20),

                  // Pitchwave Track
                  _buildTrackCard('Pitchwave', data['pitchwave'] ?? []),

                  SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTrackCard(String trackName, List<TopRankModel> top3) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                SizedBox(width: 12),
                Text(
                  '$trackName - Top 3',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo[800]),
                ),
              ],
            ),
            SizedBox(height: 16),
            if (top3.isEmpty)
              Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    Text('No rankings available',
                        style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              )
            else
              ...List.generate(
                  top3.length, (index) => _buildRankItem(top3[index], index)),
          ],
        ),
      ),
    );
  }

  Widget _buildRankItem(TopRankModel rank, int index) {
    Color bgColor = _getRankColor(index);
    IconData icon = _getRankIcon(index);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bgColor.withOpacity(0.3), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: bgColor.withOpacity(0.3), blurRadius: 8)
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${rank.userName}',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                SizedBox(height: 2),
                Text(
                  'Team: ${rank.teamName}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                ),
                if (rank.eventName.isNotEmpty)
                  Text(
                    'Event: ${rank.eventName}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${rank.rating.toStringAsFixed(1)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo[800],
                ),
              ),
              Text(
                'points',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey[400]!;
      case 2:
        return Colors.brown[400]!;
      default:
        return Colors.blue;
    }
  }

  IconData _getRankIcon(int index) {
    switch (index) {
      case 0:
        return Icons.star;
      case 1:
        return Icons.star_half;
      case 2:
        return Icons.star_border;
      default:
        return Icons.person;
    }
  }
}
