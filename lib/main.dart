import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

const int zegoAppID = 1275401625;
const String zegoAppSign = 'আপনার_পুরো_APPSIGN_এখানে_বসান';

void main() {
  runApp(const SuperTikTokApp());
}

class SuperTikTokApp extends StatelessWidget {
  const SuperTikTokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My TikTok App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();

  void _enterApp() {
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      name = 'User_${Random().nextInt(999)}';
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainHomeScreen(currentUser: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.video_collection, size: 80, color: Colors.pinkAccent),
            const SizedBox(height: 16),
            const Text('My TikTok App', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'আপনার নাম লিখুন (যেমন: Mamun)',
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
                onPressed: _enterApp,
                child: const Text('অ্যাপে প্রবেশ করুন', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final String currentUser;
  const MainHomeScreen({super.key, required this.currentUser});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  final PageController _pageController = PageController();
  int _selectedNavIndex = 0;

  final List<Map<String, dynamic>> _videos = [
    {
      'path': 'https://googleapis.com',
      'isLocal': false,
      'username': '@nature_clips',
      'caption': 'প্রকৃতির সুন্দর মুহূর্ত #nature #bangladesh',
      'sound': 'Original Sound - Nature',
      'likes': 124,
      'isLiked': false,
      'comments': <String>['খুব সুন্দর ভিডিও!', 'অসাধারণ হয়েছে ভাই'],
    },
    {
      'path': 'https://googleapis.com',
      'isLocal': false,
      'username': '@wildlife_bd',
      'caption': 'অসাধারণ অ্যানিমেশন ভিডিও #animation #video',
      'sound': 'Trending Beat - Wildlife',
      'likes': 205,
      'isLiked': false,
      'comments': <String>['দারুণ অ্যানিমেশন!'],
    },
  ];

  Future<void> _pickAndPostVideo() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickVideo(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _videos.insert(0, {
          'path': pickedFile.path,
          'isLocal': true,
          'username': '@${widget.currentUser}',
          'caption': 'আমার নতুন ভিডিও #new #upload',
          'sound': 'Original Audio - ${widget.currentUser}',
          'likes': 1,
          'isLiked': true,
          'comments': <String>[],
        });
        _selectedNavIndex = 0;
      });
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_pageController.hasClients) _pageController.jumpToPage(0);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('আপনার ভিডিওটি সফলভাবে ছাড়া হয়েছে!')),
        );
      }
    }
  }

  Future<void> _downloadVideo(String videoUrl, bool isLocal) async {
    if (isLocal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('এই ভিডিওটি ইতিমধ্যেই আপনার ফোনে আছে!')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ভিডিও ডাউনলোড হচ্ছে...')),
    );
    try {
      final tempDir = Directory.systemTemp;
      final filePath = '${tempDir.path}/tiktok_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await Dio().download(videoUrl, filePath);
      await Gal.putVideo(filePath);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ভিডিও গ্যালারিতে সেভ হয়েছে!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ব্যর্থ হয়েছে: $e')));
      }
    }
  }
  void _showComments(int videoIndex) {
    final TextEditingController commentCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final List<String> comments = _videos[videoIndex]['comments'];
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SizedBox(
                height: 400,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text('কমেন্ট (${comments.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: comments.length,
                        itemBuilder: (ctx, i) => ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(comments[i]),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: commentCtrl,
                              decoration: const InputDecoration(hintText: 'কমেন্ট লিখুন...'),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.send, color: Colors.pinkAccent),
                            onPressed: () {
                              if (commentCtrl.text.trim().isNotEmpty) {
                                setState(() {
                                  comments.add('${widget.currentUser}: ${commentCtrl.text.trim()}');
                                });
                                setModalState(() {});
                                commentCtrl.clear();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBody() {
    if (_selectedNavIndex == 3) {
      return InboxAndCallScreen(currentUser: widget.currentUser);
    }
    if (_selectedNavIndex == 4) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 45)),
            const SizedBox(height: 12),
            Text('@${widget.currentUser}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Followers: 1.5K  |  Likes: 12K'),
          ],
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: _videos.length,
      itemBuilder: (context, index) {
        final video = _videos[index];
        return Stack(
          children: [
            VideoPlayerItem(videoPath: video['path'], isLocal: video['isLocal']),
            Positioned(
              bottom: 20,
              left: 15,
              right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(video['username'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(video['caption']),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.music_note, size: 16),
                      const SizedBox(width: 4),
                      Expanded(child: Text(video['sound'], overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              right: 10,
              child: Column(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.favorite,
                      color: video['isLiked'] ? Colors.red : Colors.white,
                      size: 34,
                    ),
                    onPressed: () {
                      setState(() {
                        video['isLiked'] = !video['isLiked'];
                        video['likes'] += video['isLiked'] ? 1 : -1;
                      });
                    },
                  ),
                  Text('${video['likes']}'),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.comment, color: Colors.white, size: 32),
                    onPressed: () => _showComments(index),
                  ),
                  Text('${(video['comments'] as List).length}'),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.video_call, color: Colors.greenAccent, size: 34),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InboxAndCallScreen(currentUser: widget.currentUser),
                        ),
                      );
                    },
                  ),
                  const Text('Call/Chat'),
                  const SizedBox(height: 10),
                  IconButton(
                    icon: const Icon(Icons.download, color: Colors.white, size: 30),
                    onPressed: () => _downloadVideo(video['path'], video['isLocal']),
                  ),
                  const Text('Save'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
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
  const VideoPlayerItem({super.key, required this.videoPath, required this.isLocal});

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.isLocal
        ? VideoPlayerController.file(File(widget.videoPath))
        : VideoPlayerController.networkUrl(Uri.parse(widget.videoPath));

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
      onTap: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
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

class InboxAndCallScreen extends StatefulWidget {
  final String currentUser;
  const InboxAndCallScreen({super.key, required this.currentUser});

  @override
  State<InboxAndCallScreen> createState() => _InboxAndCallScreenState();
}

class _InboxAndCallScreenState extends State<InboxAndCallScreen> {
  final TextEditingController _roomController = TextEditingController(text: '12345');
  final TextEditingController _msgController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'sender': 'System', 'text': 'একই রুম নম্বর (যেমন 12345) দিয়ে দুই ফোন থেকে কল দিলে সরাসরি ভিডিও কল কানেক্ট হবে!'},
  ];

  void _joinVideoCall() {
    final roomID = _roomController.text.trim();
    if (roomID.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ZegoUIKitPrebuiltCall(
          appID: zegoAppID,
          appSign: zegoAppSign,
          userID: '${widget.currentUser}_${Random().nextInt(9999)}',
          userName: widget.currentUser,
          callID: roomID,
          config: ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('রিয়েল-টাইম ভিডিও কল ও মেসেজ'), backgroundColor: Colors.black),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[900],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _roomController,
                    decoration: const InputDecoration(
                      labelText: 'কল রুম নম্বর (দুই ফোনে একই দিন)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  icon: const Icon(Icons.video_call, color: Colors.white),
                  label: const Text('ভিডিও কল', style: TextStyle(color: Colors.white)),
                  onPressed: _joinVideoCall,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (ctx, i) {
                final m = _messages[i];
                final isMe = m['sender'] == widget.currentUser;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.pinkAccent : Colors.grey[800],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('${m['sender']}: ${m['text']}'),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: InputDecoration(
                      hintText: 'মেসেজ লিখুন...',
                      filled: true,
                      fillColor: Colors.grey[900],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.pinkAccent),
                  onPressed: () {
                    if (_msgController.text.trim().isNotEmpty) {
                      setState(() {
                        _messages.add({'sender': widget.currentUser, 'text': _msgController.text.trim()});
                      });
                      _msgController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
