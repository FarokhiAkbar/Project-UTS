// screens/achievement_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/colors.dart';
import '../constants/api_config.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({Key? key}) : super(key: key);

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen> {
  String _selectedSortOption = 'Latest';
  List<Map<String, dynamic>> achievements = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchAchievements();
  }

  Future<void> _fetchAchievements() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Anda harus login untuk melihat pencapaian';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('$BASE_URL/achievements'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          achievements = data['data']
              .map<Map<String, dynamic>>((achievement) => {
                    'id': achievement['id'],
                    'title': achievement['title'],
                    'content': achievement['contentCount'] ?? 0,
                    'duration': achievement['duration'] ?? '0h 0m',
                    'icon': _getIconForAchievement(achievement['type']),
                    'color': _getColorForAchievement(achievement['type']),
                    'completionDate': DateTime.parse(achievement['createdAt']),
                  })
              .toList();
          _sortAchievements();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Gagal memuat pencapaian';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Kesalahan koneksi: $e';
      });
    }
  }

  IconData _getIconForAchievement(String type) {
    switch (type.toLowerCase()) {
      case 'certificate':
        return Icons.emoji_events;
      case 'milestone':
        return Icons.star;
      case 'completion':
        return Icons.bookmark;
      default:
        return Icons.military_tech;
    }
  }

  Color _getColorForAchievement(String type) {
    switch (type.toLowerCase()) {
      case 'certificate':
        return Colors.amber.shade700;
      case 'milestone':
        return Colors.pink.shade400;
      case 'completion':
        return Colors.blue.shade600;
      default:
        return Colors.red;
    }
  }

  void _sortAchievements() {
    setState(() {
      if (_selectedSortOption == 'New') {
        achievements.sort((a, b) =>
            (b['completionDate'] as DateTime).compareTo(a['completionDate'] as DateTime));
      } else if (_selectedSortOption == 'Old') {
        achievements.sort((a, b) =>
            (a['completionDate'] as DateTime).compareTo(b['completionDate'] as DateTime));
      } else {
        achievements.sort((a, b) =>
            (b['completionDate'] as DateTime).compareTo(a['completionDate'] as DateTime));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Achievement (${achievements.length})',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedSortOption,
            onSelected: (String result) {
              setState(() {
                _selectedSortOption = result;
                _sortAchievements();
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'Latest',
                child: Text(
                  'Latest',
                  style: TextStyle(
                    color: _selectedSortOption == 'Latest'
                        ? AppColors.primaryBlue
                        : Colors.black87,
                    fontWeight: _selectedSortOption == 'Latest'
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              PopupMenuItem<String>(
                value: 'New',
                child: Text(
                  'New',
                  style: TextStyle(
                    color: _selectedSortOption == 'New'
                        ? AppColors.primaryBlue
                        : Colors.black87,
                    fontWeight: _selectedSortOption == 'New'
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              PopupMenuItem<String>(
                value: 'Old',
                child: Text(
                  'Old',
                  style: TextStyle(
                    color: _selectedSortOption == 'Old'
                        ? AppColors.primaryBlue
                        : Colors.black87,
                    fontWeight: _selectedSortOption == 'Old'
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
            child: Row(
              children: [
                Text(
                  _selectedSortOption,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: AppColors.primaryBlue),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          minimumSize: const Size(160, 44),
                        ),
                        onPressed: _fetchAchievements,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : achievements.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emoji_events, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum ada pencapaian',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Selesaikan kursus untuk mendapatkan pencapaian',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: achievements.length,
                      itemBuilder: (context, index) {
                        return _buildAchievementItem(achievements[index]);
                      },
                    ),
    );
  }

  Widget _buildAchievementItem(Map<String, dynamic> achievement) {
    IconData iconData = achievement['icon'] as IconData;
    Color iconColor = achievement['color'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement['title'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.library_books_outlined, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${achievement['content']} Content',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      achievement['duration'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Icon(
            iconData,
            color: iconColor,
            size: 48,
          ),
        ],
      ),
    );
  }
}