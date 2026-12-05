import 'package:flutter/material.dart';

void main() {
  runApp(const TikTokPrototypeApp());
}

class TikTokPrototypeApp extends StatelessWidget {
  const TikTokPrototypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TikTok Prototype',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const TikTokFeedScreen(),
    );
  }
}

class TikTokFeedScreen extends StatefulWidget {
  const TikTokFeedScreen({super.key});

  @override
  State<TikTokFeedScreen> createState() => _TikTokFeedScreenState();
}

class _TikTokFeedScreenState extends State<TikTokFeedScreen> {
  final PageController _pageController = PageController();
  int _selectedNavIndex = 0;

  final List<Map<String, String>> _videos = [
    {
      'username': '@creator_one',
      'caption': 'Morning vibes & quick Flutter prototype #tiktok #flutter',
      'sound': 'Original Sound - Creator One',
      'likes': '12.4K',
      'comments': '340',
      'shares': '89',
    },
    {
      'username': '@tech_shorts',
      'caption': 'Building an Android APK from phone using GitHub Actions!',
      'sound': 'Trending Beat - Tech Shorts',
      'likes': '28.9K',
      'comments': '912',
      'shares': '420',
    },
    {
      'username': '@daily_clips',
      'caption': 'Swipe up for the next clip! Smooth PageView demo.',
      'sound': 'Chill Lo-Fi - Daily Clips',
      'likes': '8.1K',
      'comments': '145',
      'shares': '54',
    },
  ];

  final Set<int> _likedIndexes = {};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleLike(int index) {
    setState(() {
      if (_likedIndexes.contains(index)) {
        _likedIndexes.remove(index);
      } else {
        _likedIndexes.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        itemBuilder: (context, index) {
          final item = _videos[index];
          final isLiked = _likedIndexes.contains(index);

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: index % 2 == 0
                    ? [Colors.deepPurple.shade900, Colors.black]
                    : [Colors.teal.shade900, Colors.black],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['username'] ?? '@user',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item['caption'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.music_note, size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item['sound'] ?? 'Original Sound',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () => _toggleLike(index),
                          icon: Icon(
                            Icons.favorite,
                            size: 34,
                            color: isLiked ? Colors.redAccent : Colors.white,
                          ),
                        ),
                        Text(item['likes'] ?? '0'),
                        const SizedBox(height: 16),
                        const Icon(Icons.chat_bubble, size: 30, color: Colors.white),
                        const SizedBox(height: 4),
                        Text(item['comments'] ?? '0'),
                        const SizedBox(height: 16),
                        const Icon(Icons.share, size: 30, color: Colors.white),
                        const SizedBox(height: 4),
                        Text(item['shares'] ?? '0'),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: (idx) {
          setState(() {
            _selectedNavIndex = idx;
          });
        },
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.inbox), label: 'Inbox'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
