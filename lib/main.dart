
   import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:gal/gal.dart';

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

  // শব্দসহ অনলাইন ভিডিওর তালিকা
  final List<Map<String, dynamic>> _videos = [
    {
      'path': 'https://googleapis.com',
      'isLocal': false,
      'username': '@nature_clips',
      'caption': 'প্রকৃতির সুন্দর মুহূর্ত #nature #flutter',
      'sound': 'Original Sound - Nature',
      'likes': '12.4K',
      'comments': '340',
      'shares': '89',
    },
    {
      'path': 'https://googleapis.com',
      'isLocal': false,
      'username': '@wildlife_bd',
      'caption': 'রোমাঞ্চকর ভিডিও দেখুন #wildlife #video',
      'sound': 'Trending Beat - Wildlife',
      'likes': '20.5K',
      'comments': '512',
      'shares': '420',
    },
  ];

  // ফোন থেকে ভিডিও সিলেক্ট করে অ্যাপে ছাড়ার ফাংশন
  Future<void> _pickAndPostVideo() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickVideo(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _videos.insert(0, {
          'path': pickedFile.path,
          'isLocal': true,
          'username': '@my_channel',
          'caption': 'আমার নতুন আপলোড করা ভিডিও! #new #upload',
          'sound': 'Original Audio - My Channel',
          'likes': '1',
          'comments': '0',
          'shares': '0',
        });
      });
      _pageController.jumpToPage(0);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('আপনার ভিডিওটি সফলভাবে ছাড়া হয়েছে!')),
        );
      }
    }
  }

  // ভিডিও ফোনের গ্যালারিতে ডাউনলোড (নামানো) করার ফাংশন
  Future<void> _downloadVideo(String videoUrl, bool isLocal) async {
    if (isLocal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('এই ভিডিওটি ইতিমধ্যেই আপনার ফোনে আছে!')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ভিডিও ডাউনলোড হচ্ছে, অপেক্ষা করুন...')),
    );

    try {
      final tempDir = Directory.systemTemp;
      final filePath = '${tempDir.path}/tiktok_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await Dio().download(videoUrl, filePath);
      await Gal.putVideo(filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ভিডিও সফলভাবে গ্যালারিতে সেভ হয়েছে!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ডাউনলোড ব্যর্থ হয়েছে: $e')),
        );
      }
    }
  }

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
          return Stack(
            children: [
              VideoPlayerItem(
                videoPath: video['path'],
                isLocal: video['isLocal'],
              ),
              Positioned(
                bottom: 20,
                left: 15,
                right: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video['username'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(video['caption']),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.music_note, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            video['sound'],
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 20,
                right: 12,
                child: Column(
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 32),
                    Text(video['likes']),
                    const SizedBox(height: 16),
                    const Icon(Icons.comment, color: Colors.white, size: 32),
                    Text(video['comments']),
                    const SizedBox(height: 16),
                    const Icon(Icons.share, color: Colors.white, size: 32),
                    Text(video['shares']),
                    const SizedBox(height: 16),
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.white, size: 32),
                      onPressed: () => _downloadVideo(video['path'], video['isLocal']),
                    ),
                    const Text('Save'),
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
        onTap: (index) {
          if (index == 2) {
            _pickAndPostVideo();
          } else {
            setState(() => _selectedNavIndex = index);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box, size: 32), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.inbox), label: 'Inbox'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class VideoPlayerItem extends StatefulWidget {
  final String videoPath;
  final bool isLocal;

  const VideoPlayerItem({
    super.key,
    required this.videoPath,
    required this.isLocal,
  });

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.isLocal) {
      _controller = VideoPlayerController.file(File(widget.videoPath));
    } else {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoPath));
    }

    _controller.initialize().then((_) {
      if (mounted) {
        setState(() {});
        _controller.setVolume(1.0);
        _controller.play();
        _controller.setLooping(true);
      }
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
