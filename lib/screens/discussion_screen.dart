// screens/discussion_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import '../constants/colors.dart';
import '../widgets/optimized_image.dart';
import '../constants/api_config.dart';
import 'write_review_screen.dart';

class DiscussionScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const DiscussionScreen({
    Key? key,
    required this.courseId,
    required this.courseTitle,
  }) : super(key: key);

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  String _selectedSortOption = 'Latest';
  final List<String> profileImages = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&q=80',
    'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=100&q=80',
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=100&q=80',
    'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100&q=80',
  ];
  late List<Map<String, dynamic>> discussions;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchDiscussions();
  }

  Future<void> _fetchDiscussions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      final response = await http.get(
        Uri.parse('$BASE_URL/courses/${widget.courseId}/reviews'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          discussions = data['data']
              .map<Map<String, dynamic>>((review) => {
                    'id': review['id'],
                    'name': review['user']['name'] ?? 'User',
                    'imageUrl': profileImages[Random().nextInt(profileImages.length)],
                    'text': review['comment'],
                    'likes': review['likes']?.length ?? 0,
                    'replies': 0, // Asumsikan tidak ada balasan untuk saat ini
                    'timestamp': DateTime.parse(review['createdAt']),
                    'isLiked': review['isLiked'] ?? false,
                  })
              .toList();
          _sortDiscussions();
          _isLoading = false;
        });
      } else {
        setState(() {
          discussions = [];
          _isLoading = false;
        });
        _showError('Gagal memuat diskusi');
      }
    } catch (e) {
      setState(() {
        discussions = [];
        _isLoading = false;
      });
      _showError('Kesalahan koneksi: $e');
    }
  }

  void _sortDiscussions() {
    setState(() {
      if (_selectedSortOption == 'New') {
        discussions.sort((a, b) =>
            (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));
      } else if (_selectedSortOption == 'Old') {
        discussions.sort((a, b) =>
            (a['timestamp'] as DateTime).compareTo(b['timestamp'] as DateTime));
      } else {
        discussions.sort((a, b) =>
            (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));
      }
    });
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _navigateToAddReview() async {
    final String? newReviewText = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WriteReviewScreen(courseId: widget.courseId),
      ),
    );

    if (newReviewText != null && newReviewText.isNotEmpty) {
      _submitReview(newReviewText);
    }
  }

  Future<void> _submitReview(String reviewText) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        _showError('Anda harus login untuk memberikan ulasan');
        return;
      }

      final response = await http.post(
        Uri.parse('$BASE_URL/courses/${widget.courseId}/reviews'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'comment': reviewText, 'rating': 5}), // Default rating 5
      );

      if (response.statusCode == 201) {
        setState(() {
          discussions.insert(
            0,
            {
              'id': DateTime.now().millisecondsSinceEpoch.toString(),
              'name': 'You',
              'imageUrl': profileImages[3],
              'text': reviewText,
              'likes': 0,
              'replies': 0,
              'timestamp': DateTime.now(),
              'isLiked': false,
            },
          );
          _sortDiscussions();
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ulasan berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final errorData = json.decode(response.body);
        _showError(errorData['message'] ?? 'Gagal mengirim ulasan');
      }
    } catch (e) {
      _showError('Kesalahan: $e');
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _toggleLike(int index) async {
    final reviewId = discussions[index]['id'];
    final isLiked = discussions[index]['isLiked'] as bool;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        _showError('Anda harus login untuk menyukai ulasan');
        return;
      }

      http.Response response;
      if (isLiked) {
        response = await http.delete(
          Uri.parse('$BASE_URL/reviews/$reviewId/like'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } else {
        response = await http.post(
          Uri.parse('$BASE_URL/reviews/$reviewId/like'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }

      if (response.statusCode == 200) {
        setState(() {
          discussions[index]['isLiked'] = !isLiked;
          discussions[index]['likes'] = isLiked
              ? (discussions[index]['likes'] as int) - 1
              : (discussions[index]['likes'] as int) + 1;
        });
      } else {
        final errorData = json.decode(response.body);
        _showError(errorData['message'] ?? 'Gagal menyukai ulasan');
      }
    } catch (e) {
      _showError('Kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.courseTitle,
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
                _sortDiscussions();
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
          : Stack(
              children: [
                ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                  itemCount: discussions.length,
                  itemBuilder: (context, index) {
                    return _buildDiscussionItem(discussions[index], index);
                  },
                ),
                if (!_isLoading && discussions.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Belum ada ulasan untuk kursus ini. Jadilah yang pertama memberikan ulasan!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        )
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _navigateToAddReview,
                      child: Text(
                        _isSubmitting ? 'LOADING...' : 'ADD REVIEW',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDiscussionItem(Map<String, dynamic> discussion, int index) {
    final hasActions = discussion['likes'] != null;
    final isLiked = discussion['isLiked'] as bool?;
    final likes = discussion['likes'] as int?;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: optimizedNetwork(context, discussion['imageUrl'], width: 48, height: 48),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discussion['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      discussion['text'],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    if (hasActions) const SizedBox(height: 12),
                    if (hasActions)
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _toggleLike(index),
                            child: Row(
                              children: [
                                Icon(
                                  isLiked == true
                                      ? Icons.thumb_up_alt
                                      : Icons.thumb_up_alt_outlined,
                                  size: 16,
                                  color: isLiked == true ? Colors.green : null,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${likes ?? 0} Like',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          const Icon(Icons.reply_outlined, size: 16, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            '${discussion['replies']} Reply',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
        ],
      ),
    );
  }
}