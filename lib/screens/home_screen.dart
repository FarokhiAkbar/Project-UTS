// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/colors.dart';
import '../widgets/optimized_image.dart';
import '../constants/api_config.dart';
import 'course_detail_screen.dart';
import 'courses_screen.dart';
import 'messages_list_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _currentPage = 0;
  int _selectedCategory = 0;
  final PageController _pageController = PageController();
  bool _isLoading = true;
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _featuredCourses = [];

  final List<String> _categories = [
    'Design',
    'Marketing',
    'Business',
    'Finance',
    'Technology',
  ];

  final List<String> _categoryEmojis = [
    '🎨',
    '📢',
    '💼',
    '💰',
    '💻',
  ];

  final List<String> _profileImageUrls = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&q=80',
    'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=100&q=80',
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=100&q=80',
    'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  Future<void> _fetchCourses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        // Jika tidak ada token, kita tetap menampilkan halaman home
        // tapi mungkin dengan fitur terbatas
        _loadDummyData();
        return;
      }

      final response = await http.get(
        Uri.parse('$BASE_URL/courses'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> coursesData = responseData['data'];

        setState(() {
          _isLoading = false;
          // Ambil 3 course pertama sebagai featured courses
          _featuredCourses = coursesData.take(3).map((course) {
            return {
              'id': course['id'],
              'title': course['title'] ?? 'No Title',
              'instructor': course['instructor']?['name'] ?? 'Unknown Instructor',
              'rating': 4.5, // Default rating
              'students': 456, // Default students
              'imageUrl': 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400',
            };
          }).toList();

          // Ambil semua courses untuk ditampilkan
          _courses = coursesData.map((course) {
            return {
              'id': course['id'],
              'category': course['category'] ?? 'COURSE',
              'title': course['title'] ?? 'No Title',
              'description': course['description'] ?? 'No Description',
              'content': '${course['description']?.length ?? 0} Content',
              'rating': 4.5, // Default rating
              'price': '\$${course['price'] ?? '0'}',
              'imageUrl': 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400',
            };
          }).toList();
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        _loadDummyData();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _loadDummyData();
    }
  }

  void _loadDummyData() {
    setState(() {
      _featuredCourses = [
        {
          'id': '1',
          'title': 'Principal UI Design',
          'instructor': 'Expert Instructor',
          'rating': 4.8,
          'students': 459,
          'imageUrl': 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400',
        },
        {
          'id': '2',
          'title': 'Complete Web Development',
          'instructor': 'Tech Expert',
          'rating': 4.6,
          'students': 1024,
          'imageUrl': 'https://images.unsplash.com/photo-1542831371-29a4bb5a5ad5?w=400',
        },
        {
          'id': '3',
          'title': 'Data Science Fundamentals',
          'instructor': 'Data Scientist',
          'rating': 4.9,
          'students': 780,
          'imageUrl': 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=400',
        },
      ];

      _courses = [
        {
          'id': '4',
          'category': 'MARKETING',
          'title': 'Search Engine Optimization Basic for Beginner',
          'description': 'Learn the fundamentals of SEO to improve your website ranking',
          'content': '26 Content',
          'rating': 4.5,
          'price': '\$5.6',
          'imageUrl': 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=400',
        },
        {
          'id': '5',
          'category': 'DESIGN',
          'title': 'User Experience Design for Beginner',
          'description': 'Master the principles of UX design for better user experiences',
          'content': '24 Content',
          'rating': 4.7,
          'price': '\$4.8',
          'imageUrl': 'https://images.unsplash.com/photo-1581291518633-83b4ebd1d83e?w=400',
        },
        {
          'id': '6',
          'category': 'DESIGN',
          'title': 'User Interface Design for Beginner',
          'description': 'Create beautiful and functional UI designs',
          'content': '28 Content',
          'rating': 4.2,
          'price': '\$3.9',
          'imageUrl': 'https://images.unsplash.com/photo-1586717791821-3f44a563fa4c?w=400',
        },
        {
          'id': '7',
          'category': 'LANGUAGE',
          'title': 'Basic Tips & Trick for TOEFL Must You Know',
          'description': 'Essential tips and tricks to ace your TOEFL exam',
          'content': '26 Content',
          'rating': 3.6,
          'price': '\$6.2',
          'imageUrl': 'https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=400',
        },
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ajari',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, size: 26),
                        color: Colors.black87,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationsScreen(),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Search Bar
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Search here',
                                  hintStyle: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 15,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey[400],
                                    size: 22,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Featured Courses Carousel
                          SizedBox(
                            height: 200,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: _featuredCourses.length,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentPage = index;
                                });
                              },
                              itemBuilder: (context, index) {
                                return _buildFeaturedCard(_featuredCourses[index]);
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Animated Page Indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_featuredCourses.length, (index) {
                              bool isActive = index == _currentPage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: isActive ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isActive ? AppColors.primaryBlue : Colors.grey[300],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 24),
                          // Categories Section
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text(
                              'Categories',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Categories List
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(left: 20),
                              scrollDirection: Axis.horizontal,
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                return _buildCategoryChip(
                                  _categoryEmojis[index],
                                  _categories[index],
                                  _selectedCategory == index,
                                  () {
                                    setState(() {
                                      _selectedCategory = index;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Popular Course Section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Popular Course',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const CoursesScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'View more',
                                    style: TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Popular Courses List - FIXED HEIGHT
                          SizedBox(
                            height: 310, // Dikurangi dari 320 menjadi 310
                            child: ListView(
                              padding: const EdgeInsets.only(left: 20),
                              scrollDirection: Axis.horizontal,
                              children: _courses.take(2).map((course) {
                                return _buildPopularCourseCard(
                                  course['category'],
                                  course['title'],
                                  course['content'],
                                  course['rating'],
                                  course['imageUrl'],
                                  course['id'],
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Recent Course Section
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text(
                              'Recent Course',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Recent Courses List
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Column(
                              children: _courses.skip(2).take(2).map((course) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _buildRecentCourseItem(
                                    course['category'],
                                    course['title'],
                                    course['content'],
                                    course['rating'],
                                    course['imageUrl'],
                                    course['id'],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 80), // Extra space at bottom
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildFeaturedCard(Map<String, dynamic> course) {
    final colors = [
      [AppColors.orange, const Color(0xFFFF6B35)],
      [Colors.green, const Color(0xFF2ECC71)],
      [Colors.purple, const Color(0xFF9B59B6)],
      [Colors.blue, const Color(0xFF3498DB)],
    ];

    final colorIndex = (_featuredCourses.indexOf(course) % colors.length);
    final gradientColors = colors[colorIndex];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: 0,
            child: Opacity(
              opacity: 0.15,
              child: const Icon(
                Icons.school_outlined,
                size: 100,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course['title'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${course['students']} Students',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      course['rating'].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.person, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        course['instructor'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: 85,
                      height: 32,
                      child: Stack(
                        children: List.generate(4, (i) {
                          return Positioned(
                            left: i * 16.0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                image: DecorationImage(
                                  image: optimizedNetwork(context, _profileImageUrls[i], width: 28, height: 28),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${course['students']}+ Joined',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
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
    );
  }

  Widget _buildCategoryChip(
    String emoji,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk menampilkan rating bintang
  Widget _buildStarRating(double rating) {
    int fullStars = rating.floor();
    bool hasHalfStar = (rating - fullStars) >= 0.5;
    int emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

    return Row(
      children: [
        // Bintang penuh
        ...List.generate(
          fullStars,
          (index) => const Icon(
            Icons.star,
            color: AppColors.orange,
            size: 16,
          ),
        ),
        // Bintang setengah
        if (hasHalfStar)
          const Icon(
            Icons.star_half,
            color: AppColors.orange,
            size: 16,
          ),
        // Bintang kosong
        ...List.generate(
          emptyStars,
          (index) => const Icon(
            Icons.star_border,
            color: AppColors.orange,
            size: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildPopularCourseCard(
    String category,
    String title,
    String content,
    double rating,
    String imageUrl,
    String courseId,
  ) {

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(
              category: category,
              title: title,
              content: content,
              rating: rating,
              imageUrl: imageUrl,
              reviewCount: 128,
              joinedCount: 456,
            ),
          ),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hasMax = constraints.maxHeight.isFinite;
          final double? containerHeight = hasMax ? constraints.maxHeight : null;
          final double imageHeight = hasMax ? math.min(120.0, constraints.maxHeight * 0.55).toDouble() : 120.0;
          final contentWidget = Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12), // Reduced padding to fit
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.content_copy, size: 15, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        content,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Rating bintang
                    _buildStarRating(rating),
                  ],
                ),
              ],
            ),
          );

          return Container(
            width: 280,
            height: containerHeight,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Container(
                      height: imageHeight, // responsive image height
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        image: DecorationImage(
                          image: optimizedNetwork(context, imageUrl, width: 280, height: imageHeight),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    // Tombol play di pojok kanan bawah - DIPERBAIKI (tidak keluar dari batas card)
                    Positioned(
                      right: 12,
                      bottom: 8, // position inside image area
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ],
                ),
                // Use Expanded when container has bounded height to avoid overflow
                if (hasMax)
                  Expanded(child: contentWidget)
                else
                  contentWidget,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentCourseItem(
    String category,
    String title,
    String content,
    double rating,
    String imageUrl,
    String courseId,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(
              category: category,
              title: title,
              content: content,
              rating: rating,
              imageUrl: imageUrl,
              reviewCount: 98,
              joinedCount: 324,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
                image: DecorationImage(
                  image: optimizedNetwork(context, imageUrl, width: 100, height: 100),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.content_copy, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          content,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        // Rating style seperti gambar (icon + angka)
                        const Icon(Icons.star, color: AppColors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toString(),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          
          if (index == 1) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const CoursesScreen()),
              (route) => false,
            );
          } else if (index == 2) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const MessagesListScreen()),
              (route) => false,
            );
          } else if (index == 3) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
              (route) => false,
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline),
            activeIcon: Icon(Icons.play_circle),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}