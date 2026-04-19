import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../../Reuse/reuse_indicator.dart';


class NewArticlesdetailspage extends StatefulWidget {
  const NewArticlesdetailspage({super.key});

  @override
  State<NewArticlesdetailspage> createState() => _NewArticlesdetailspageState();
}

class _NewArticlesdetailspageState extends State<NewArticlesdetailspage> {
  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset('Assets/attivideo.mp4')
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.001),
            child: Row(
              children: [
                Transform.translate(
                  offset: const Offset(0, 6),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                ),
                SizedBox(
                  width: width * 0.01,
                ),
                Transform.translate(
                  offset: const Offset(0, 6),
                  child: Text(
                    "Blog Name",
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: width * 0.05,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF000000),
                    ),
                  ),
                ),
              ],
            )),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        color: Colors.white,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                top: height * 0.02,
                bottom: height * 0.02,
                left: width * 0.05,
                right: width * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: mediaquery.width * 0.99,
                    height: mediaquery.height * 0.25,
                    color: Colors.black,
                    child: _videoController.value.isInitialized
                        ? GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_videoController.value.isPlaying) {
                                  _videoController.pause();
                                } else {
                                  _videoController.play();
                                }
                              });
                            },
                            child: Stack(
                              children: [
                                VideoPlayer(_videoController),
                                if (!_videoController.value.isPlaying)
                                  Positioned.fill(
                                    child: Container(
                                      color: Colors.black.withOpacity(0.4),
                                      child: Center(
                                        child: Icon(
                                          Icons.play_circle_fill,
                                          color: Colors.white,
                                          size: width * 0.15,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: height * 0.01,
                                  left: width * 0.02,
                                  child: IconButton(
                                    icon: Icon(
                                      _videoController.value.volume > 0
                                          ? Icons.volume_up
                                          : Icons.volume_off,
                                      color: Colors.white,
                                      size:DeviceUtils.isTablet(context) ? width * 0.04: width * 0.07,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (_videoController.value.volume > 0) {
                                          _videoController.setVolume(0);
                                        } else {
                                          _videoController.setVolume(1.0);
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        : buildCustomCircularProgressIndicator(),
                  ),
                ),
                SizedBox(height: height * 0.02),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: width * 0.01, vertical: height * 0.001),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Coffee Culture',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize:DeviceUtils.isTablet(context) ?width * 0.020 : width * 0.025,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      'Visit Le Atti Cafe Today',
                      style: TextStyle(
                        fontSize:DeviceUtils.isTablet(context) ?width * 0.025 :width * 0.053,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    // Row(
                    //   children: [
                    //     InkWell(
                    //       onTap: () {
                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) => const Savedarticlespage(),
                    //           ),
                    //         );
                    //       },
                    //       child: Image.asset(
                    //         'Assets/ArticlesPage/save.png',
                    //         width: mediaquery.width * 0.07,
                    //         height: mediaquery.height * 0.05,
                    //       ),
                    //     ),
                    //     SizedBox(width: width * 0.03),
                    //     Image.asset(
                    //       'Assets/ArticlesPage/share.png',
                    //       width: mediaquery.width * 0.07,
                    //       height: mediaquery.height * 0.05,
                    //     ),
                    //     SizedBox(width: width * 0.02),
                    //   ],
                    // ),
                  ],
                ),
                SizedBox(height: height * 0.01),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 16,
                      backgroundImage:
                          AssetImage('Assets/ProfilePage/profile.png'),
                    ),
                    SizedBox(width: width * 0.02),
                    Text(
                      'James',
                      style: TextStyle(
                        fontSize:DeviceUtils.isTablet(context) ?width * 0.020:  width * 0.042,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.02),
                Text(
                    'Experience the magic of Le Atti Cafe—where great coffee meets great company. '
                        'Whether you\'re here for a quick caffeine fix, a relaxing brunch, or a moment of inspiration, '
                        'we promise a taste of happiness in every cup.\n\n'
                        '☕ Le Atti Cafe – Brewing Moments, One Cup at a Time.',
                  style: TextStyle(
                    fontSize:DeviceUtils.isTablet(context) ?width * 0.02: width * 0.04,
                    color: const Color(0xFF686868),
                    height: height * 0.0018,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
