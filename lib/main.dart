
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const TikTokPrototypeApp());
}

class TikTokPrototypeApp extends StatelessWidget {
  const TikTokPrototypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My TikTok App',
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
      'path': 'assets-for-api-docs/assets/videos/bee.mp4',
      'username': '@nature_clips',
      'caption': 'প্রকৃতির সুন্দর মুহূর্ত #nature #flutter',
      'sound': 'Original Sound - Nature',
      'likes': '12.4K',
      'comments': '340',
      'shares': '89',
    },
    {
      'path': 'assets-for-api-docs/assets/videos/butterfly.mp4',
      'username': '@wildlife_bd',
      'caption': 'প্রজাপতির উড়ে বেড়ানো #butterfly #video',
      'sound': 'Trending Beat - Wildlife',
      'likes': '28.9K',
      'comments': '912',
      'shares': '420',
    },
  ];

  final Set<int> _likedIndexes = {};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        itemBuilder: (context, index) {
          final video = _videos[index];
          final isLiked = _likedIndexes.contains(index);

          return Stack(
            fit: StackFit.expand,
            children: [
              VideoPlayerItem(videoPath: video['path']!),
              Positioned(
                right: 12,
                bottom: 90,
                child: Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.favorite,
                        size: 36,
                        color: isLiked ? Colors.red : Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isLiked) {
                            _likedIndexes.remove(index);
                          } else {
                            _likedIndexes.add(index);
                          }
                        });
                      },
                    ),
                    Text(video['likes']!),
                    const SizedBox(height: 16),
                    const Icon(Icons.comment, size: 34, color: Colors.white),
                    const SizedBox(height: 4),
                    Text(video['comments']!),
                    const SizedBox(height: 16),
                    const Icon(Icons.share, size: 34, color: Colors.white),
                    const SizedBox(height: 4),
                    Text(video['shares']!),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 80,
                bottom: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video['username']!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(video['caption']!),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.music_note, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            video['sound']!,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedNavIndex,
        onTap: (index) => setState(() => _selectedNavIndex = index),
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

class VideoPlayerItem extends StatefulWidget {
  final String videoPath;
  const VideoPlayerItem({super.key, required this.videoPath});

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    final uri = Uri.https('flutter.github.io', widget.videoPath);
    _controller = VideoPlayerController.networkUrl(uri)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
        _controller.setLooping(true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return GestureDetector(
      onTap: () {
        setState(() {
          _controller.value.isPlaying ? _controller.pause() : _controller.play();
        });
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller.value.size.width,
            height: _controller.value.size.height,
            child: VideoPlayer(_controller),
          ),
        ),
      ),
    );
  }
}
