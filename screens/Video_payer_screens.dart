import 'package:flutter/material.dart';
import 'package:flutter_second_project/IPTV4/screens/full_screens_video_player.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String kanalAdi;
  final String videoUrl;

  const VideoPlayerScreen({
    required this.kanalAdi,
    required this.videoUrl,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.videoUrl.isEmpty) {
    // Kullanıcıya hata gösterebilir veya geri dönebilirsin
    print("HATA: videoUrl boş!");
    return;
  }
   try{
     _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl ))
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      });
  }catch(e){
    print('Hatalı video urş $e');
  }
   }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  void _goFullScreen() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FullScreenVideoPlayer(controller: _controller),
    ),
  );
}

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.kanalAdi)),
      body: Center(
        child: _isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    VideoPlayer(_controller),
                    VideoProgressIndicator(_controller, allowScrubbing: true),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _controller.value.isPlaying
                                    ? _controller.pause()
                                    : _controller.play();
                              });
                            },
                            icon: Icon(
                              _controller.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          IconButton(onPressed: _goFullScreen,
                           icon: Icon(Icons.fullscreen,size: 30,color: Colors.white,))
                          
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : CircularProgressIndicator(),
      ),
    );
  }
}
