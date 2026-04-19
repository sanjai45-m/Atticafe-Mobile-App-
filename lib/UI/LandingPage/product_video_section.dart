import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';
import 'package:shimmer/shimmer.dart';
import '../../Provider/DashboardProvider/product_advertisment_video_provider.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';

class ProductAdvertisementVideoWidget extends StatefulWidget {
  const ProductAdvertisementVideoWidget({super.key});

  @override
  State<ProductAdvertisementVideoWidget> createState() => _ProductAdvertisementVideoWidgetState();
}

class _ProductAdvertisementVideoWidgetState extends State<ProductAdvertisementVideoWidget> {
  final PageController _pageController = PageController();
  late List<VideoPlayerController> _videoControllers = [];
  int _currentVideoIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchProductAdvertisementVideos());
  }

  Future<void> _fetchProductAdvertisementVideos() async {
    final provider = Provider.of<GetProductadvertismentvideoprovider>(context, listen: false);
    await provider.FetchProductAdvertismentVideo();

    setState(() {
      _videoControllers = provider.getproductadvertismentvideo.map((video) {
        VideoPlayerController controller = VideoPlayerController.network(Baseurl.imageurl + video.videoPath);
        controller.initialize().then((_) {
          controller.setVolume(0);
          controller.setLooping(true);
          if (_videoControllers.isNotEmpty && _currentVideoIndex == 0) {
            _videoControllers[0].play();
          }
          setState(() {});
        });

        return controller;
      }).toList();

      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Consumer<GetProductadvertismentvideoprovider>(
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



        if (_videoControllers.isEmpty) {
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
                  itemCount: _videoControllers.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentVideoIndex = index;
                      for (int i = 0; i < _videoControllers.length; i++) {
                        if (i == index) {
                          _videoControllers[i].play();
                        } else {
                          _videoControllers[i].pause();
                        }
                      }
                    });
                  },
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      child: SizedBox(
                        width: double.infinity,
                        child: ReUseWidgets().buildProductVideoPlayer(
                          context,
                          _videoControllers[index],
                          'video-$index',
                          this,
                        ),
                      ),
                    );
                  },

                ),
                if (_videoControllers.length > 1)
                  Positioned(
                    bottom: height * 0.015,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AnimatedSmoothIndicator(
                        activeIndex: _currentVideoIndex,
                        count: _videoControllers.length,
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
      },
    );
  }

  @override
  void dispose() {
    for (var controller in _videoControllers) {
      controller.dispose();
    }
    _videoControllers.clear();
    super.dispose();
  }
}

