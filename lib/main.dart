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
      theme: ThemeData.dark(),
      home: const FeedScreen(),
    );
  }
}

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final PageController _pageController = PageController();
  final List<bool> _liked = [false, false, false];

  final List> _videos = [
    {
      'user': '@creator_one',
      'caption': 'First short video prototype #flutter #tiktok',
      'color': '0xFF1E293B',
    },
    {
      'user': '@creator_two',
      'caption': 'Swipe up for the next clip #mobileapp',
      'color': '0xFF311042',
    },
    {
      'user': '@creator_three',
      'caption': 'Building an Android APK with GitHub Actions',
      'color': '0xFF0F3D3E',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        itemBuilder: (context, index) {
          final item = _videos[index];
          return Container(
            color: Color(int.parse(item['color']!)),
            padding: const EdgeInsets.all(20),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_circle_fill, size: 72, color: Colors.white70),
                      const SizedBox(height: 12),
                      Text(
                        'Video Clip ${index + 1}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 90,
                  child: Column(
                    children: [
                      IconButton(
                        iconSize: 36,
                        onPressed: () {
                          setState(() {
                            _liked[index] = !_liked[index];
                          });
                        },
                        icon: Icon(
                          _liked[index] ? Icons.favorite : Icons.favorite_border,
                          color: _liked[index] ? Colors.red : Colors.white,
                        ),
                      ),
                      Text(_liked[index] ? '101' : '100'),
                      const SizedBox(height: 16),
                      const Icon(Icons.chat_bubble_outline, size: 32),
                      const SizedBox(height: 4),
                      const Text('24'),
                      const SizedBox(height: 16),
                      const Icon(Icons.share, size: 32),
                      const SizedBox(height: 4),
                      const Text('Share'),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 70,
                  bottom: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['user']!,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['caption']!,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
