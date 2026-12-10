ঠিক আছে, আপনার সুবিধার জন্য সম্পূর্ণ কোডটি নিচে আবার দেওয়া হলো। আপনি কপি করে নতুনভাবে বসিয়ে নিতে পারেন:
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:gal/gal.dart';

final ValueNotifier<List>> sharedVideosNotifier =
    ValueNotifier<List>>([
  {
    'path': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'isLocal': false,
    'username': '@nature_clips',
    'caption': 'প্রকৃতির সুন্দর মুহূর্ত #nature #bangladesh',
    'sound': 'Original Sound - Nature',
    'likes': 124,
    'isLiked': false,
    'comments': <String>['খুব সুন্দর ভিডিও!', 'অসাধারণ হয়েছে ভাই'],
  },
  {
    'path': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'isLocal': false,
    'username': '@wildlife_bd',
    'caption': 'অসাধারণ অ্যানিমেশন ভিডিও #animation #video',
    'sound': 'Trending Beat - Wildlife',
    'likes': 205,
    'isLiked': false,
    'comments': <String>['দারুণ অ্যানিমেশন!'],
  },
]);

final ValueNotifier<List>> sharedMessagesNotifier =
    ValueNotifier<List>>([
  {
    'sender': 'System',
    'type': 'text',
    'text': 'এখানে টেক্সট ও ভয়েস মেসেজ আদান-প্রদান করুন।',
  },
]);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SocialVideoApp());
}

class SocialVideoApp extends StatelessWidget {
  const SocialVideoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Social Video & Chat',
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

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _enterApp() {
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      name = 'User_${Random().nextInt(999)}';
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(currentUser: name)),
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
            const Text('Social Video & Chat', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'আপনার নাম লিখুন',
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
                child: const Text('প্রবেশ করুন', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String currentUser;
  const HomeScreen({super.key, required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  final Dio _dio = Dio();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _dio.close();
    super.dispose();
  }

  Future<void> _pickAndPostVideo() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile == null || !mounted) return;

    final captionCtrl = TextEditingController(text: 'আমার নতুন ভিডিও #viral');
    final soundCtrl = TextEditingController(text: 'Original Sound');

    final bool? shouldPost = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('ভিডিও পোস্ট করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: captionCtrl, decoration: const InputDecoration(labelText: 'ক্যাপশন')),
            const SizedBox(height: 10),
            TextField(controller: soundCtrl, decoration: const InputDecoration(labelText: 'সাউন্ড')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('বাতিল')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('পোস্ট', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldPost != true || !mounted) return;

    final updated = List>.from(sharedVideosNotifier.value);
    updated.insert(0, {
      'path': pickedFile.path,
      'isLocal': true,
      'username': '@${widget.currentUser}',
      'caption': captionCtrl.text.trim(),
      'sound': soundCtrl.text.trim(),
      'likes': 1,
      'isLiked': true,
      'comments': <String>[],
    });
    sharedVideosNotifier.value = updated;
    setState(() => _selectedIndex = 0);
  }

  void _toggleLike(int index, {bool forceLike = false}) {
    final updated = List>.from(sharedVideosNotifier.value);
    final item = updated[index];
    final bool currentLiked = item['isLiked'] as bool;
    final bool nextLiked = forceLike ? true : !currentLiked;
    if (currentLiked == nextLiked) return;
    final int nextLikes = (item['likes'] as int) + (nextLiked ? 1 : -1);
    updated[index] = {
      ...item,
      'isLiked': nextLiked,
      'likes': nextLikes < 0 ? 0 : nextLikes,
    };
    sharedVideosNotifier.value = updated;
  }

  Future<void> _downloadVideo(String url, bool isLocal) async {
    if (isLocal) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ভিডিওটি ইতিমধ্যেই ডিভাইসে আছে')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ডাউনলোড হচ্ছে...')));
    try {
      final savePath = '${Directory.systemTemp.path}/video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await _dio.download(url, savePath);
      await Gal.putVideo(savePath);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('গ্যালারিতে সেভ হয়েছে!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ব্যর্থ: $e')));
    }
  }

  void _showComments(int videoIndex) {
    final TextEditingController commentCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          final List<String> comments = List<String>.from(sharedVideosNotifier.value[videoIndex]['comments']);
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: SizedBox(
              height: 380,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('কমেন্ট (${comments.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(comments[i]),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Expanded(child: TextField(controller: commentCtrl, decoration: const InputDecoration(hintText: 'কমেন্ট লিখুন'))),
                        IconButton(
                          icon: const Icon(Icons.send, color: Colors.pinkAccent),
                          onPressed: () {
                            if (commentCtrl.text.trim().isNotEmpty) {
                              final updated = List>.from(sharedVideosNotifier.value);
                              final nextComments = List<String>.from(updated[videoIndex]['comments'])
                                ..add('${widget.currentUser}: ${commentCtrl.text.trim()}');
                              updated[videoIndex] = {...updated[videoIndex], 'comments': nextComments};
                              sharedVideosNotifier.value = updated;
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
      ),
    ).whenComplete(() => commentCtrl.dispose());
  }

  Widget _buildFeed() {
    return ValueListenableBuilder<List>>(
      valueListenable: sharedVideosNotifier,
      builder: (context, videos, _) {
        return PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            return Stack(
              children: [
                VideoPlayerItem(
                  path: video['path'],
                  isLocal: video['isLocal'],
                  onDoubleTap: () => _toggleLike(index, forceLike: true),
                ),
                Positioned(
                  left: 14,
                  right: 78,
                  bottom: 22,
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
                  right: 10,
                  bottom: 22,
                  child: Column(
                    children: [
                      IconButton(
                        icon: Icon(Icons.favorite, size: 34, color: video['isLiked'] ? Colors.red : Colors.white),
                        onPressed: () => _toggleLike(index),
                      ),
                      Text('${video['likes']}'),
                      const SizedBox(height: 12),
                      IconButton(
                        icon: const Icon(Icons.comment, size: 32),
                        onPressed: () => _showComments(index),
                      ),
                      Text('${(video['comments'] as List).length}'),
                      const SizedBox(height: 12),
                      IconButton(
                        icon: const Icon(Icons.download, size: 30),
                        onPressed: () => _downloadVideo(video['path'], video['isLocal']),
                      ),
                      const Text('সেভ'),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedIndex == 3 ? ChatScreen(currentUser: widget.currentUser) : _buildFeed(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 2) {
            _pickAndPostVideo();
          } else {
            setState(() => _selectedIndex = index);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ফিড'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'ডিসকভার'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box, size: 32), label: 'পোস্ট'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'চ্যাট'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'প্রোফাইল'),
        ],
      ),
    );
  }
}

class VideoPlayerItem extends StatefulWidget {
  final String path;
  final bool isLocal;
  final VoidCallback onDoubleTap;
  const VideoPlayerItem({super.key, required this.path, required this.isLocal, required this.onDoubleTap});

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;
  bool _isMuted = false;
  bool _hasError = false;
  bool _heartVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.isLocal ? VideoPlayerController.file(File(widget.path)) : VideoPlayerController.networkUrl(Uri.parse(widget.path));
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller.setLooping(true);
      _controller.play();
    }).catchError((_) {
      if (mounted) setState(() => _hasError = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return const Center(child: Text('ভিডিও লোড হয়নি'));
    if (!_controller.value.isInitialized) return const Center(child: CircularProgressIndicator());

    return Stack(
      children: [
        GestureDetector(
          onTap: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
          onDoubleTap: () {
            widget.onDoubleTap();
            setState(() => _heartVisible = true);
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted) setState(() => _heartVisible = false);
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
        ),
        if (_heartVisible) const Center(child: Icon(Icons.favorite, color: Colors.redAccent, size: 110)),
        Positioned(
          top: 45,
          right: 16,
          child: IconButton(
            style: IconButton.styleFrom(backgroundColor: Colors.black54),
            icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
            onPressed: () {
              setState(() {
                _isMuted = !_isMuted;
                _controller.setVolume(_isMuted ? 0.0 : 1.0);
              });
            },
          ),
        ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String currentUser;
  const ChatScreen({super.key, required this.currentUser});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendText() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    final updated = List>.from(sharedMessagesNotifier.value)
      ..add({'sender': widget.currentUser, 'type': 'text', 'text': text});
    sharedMessagesNotifier.value = updated;
    _msgController.clear();
  }

  void _sendVoiceNote() {
    final updated = List>.from(sharedMessagesNotifier.value)
      ..add({'sender': widget.currentUser, 'type': 'voice', 'text': '🔊 ভয়েস নোট'});
    sharedMessagesNotifier.value = updated;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 48, bottom: 8),
          child: Text('মেসেজ ও ভয়েস আদান-প্রদান', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ValueListenableBuilder<List>>(
            valueListenable: sharedMessagesNotifier,
            builder: (context, messages, _) {
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (ctx, i) {
                  final m = messages[i];
                  final isMe = m['sender'] == widget.currentUser;
                  final isVoice = m['type'] == 'voice';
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
              IconButton(icon: const Icon(Icons.mic, color: Colors.blueAccent), onPressed: _sendVoiceNote),
              IconButton(icon: const Icon(Icons.send, color: Colors.pinkAccent), onPressed: _sendText),
            ],
          ),
        ),
      ],
    );
  }
}

