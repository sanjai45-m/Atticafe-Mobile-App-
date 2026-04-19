import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';
import '../../Provider/DashboardProvider/store_advertisment_video_provider.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';

class StoreAdvertisementVideoWidget extends StatefulWidget {
  const StoreAdvertisementVideoWidget({super.key});

  @override
  State<StoreAdvertisementVideoWidget> createState() => _StoreAdvertisementVideoWidgetState();
}

class _StoreAdvertisementVideoWidgetState extends State<StoreAdvertisementVideoWidget> {
  final PageController _pageController = PageController();
  late List<VideoPlayerController> _VideoControllers = [];
  int _currentVideoIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchStoreAdvertisementVideos());
  }

  Future<void> _fetchStoreAdvertisementVideos() async {
    final provider = Provider.of<GetStoreadvertismentvideoprovider>(context, listen: false);
    await provider.FetchStoreAdvertismentVideo();

    setState(() {
      _VideoControllers = provider.getstoreadvertismentvideo.map((video) {
        VideoPlayerController controllers = VideoPlayerController.network(Baseurl.imageurl + video.videoPath);
        controllers.initialize().then((_) {
          controllers.setVolume(0);
          controllers.setLooping(true);
          if (_VideoControllers.isNotEmpty && _currentVideoIndex == 0) {
            _VideoControllers[0].play();
          }
          setState(() {});
        });
        return controllers;
      }).toList();
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Consumer<GetStoreadvertismentvideoprovider>(
        builder: (context, videoProvider, child) {
          if (videoProvider.isLoading || !_isInitialized) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.053),
              child: SizedBox(
                height: height * 0.24,
                width: width * 0.9,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    height: height * 0.24,
                    width: width * 0.9,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            );
          }
          if (videoProvider.getstoreadvertismentvideo.isEmpty) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.053),
            child: SizedBox(
              height: height * 0.24,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _VideoControllers.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentVideoIndex = index;
                        for (int i = 0; i < _VideoControllers.length; i++) {
                          if (i == index) {
                            _VideoControllers[i].play();
                          } else {
                            _VideoControllers[i].pause();
                          }
                        }
                      });
                    },
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        child: SizedBox(
                          width: double.infinity,
                          child: ReUseWidgets().buildVideoPlayer(
                            context, // Pass the BuildContext
                            _VideoControllers[index], // Pass your video controller
                            'video-$index', // Unique key
                            this, // Pass the State object (e.g., `this` if called from a StatefulWidget)
                          ),
                        ),
                      );
                    },
                  ),
                  if (_VideoControllers.length > 1)
                    Positioned(
                      bottom: height * 0.015,
                      left: width * 0,
                      right: width * 0,
                      child: Center(
                        child: AnimatedSmoothIndicator(
                          activeIndex: _currentVideoIndex,
                          count: _VideoControllers.length,
                          effect: WormEffect(
                            dotHeight: height * 0.008,
                            dotWidth: width * 0.016,
                            activeDotColor: Colors.orange,
                            dotColor: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        });
  }

  @override
  void dispose() {
    for (var controller in _VideoControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

