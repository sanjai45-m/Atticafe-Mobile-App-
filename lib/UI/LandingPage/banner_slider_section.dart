// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:smooth_page_indicator/smooth_page_indicator.dart';
// import 'package:shimmer/shimmer.dart';
// import '../../Provider/EventPageProvider/upcoming_events_provider.dart';
// import '../../UrlConfig/baseurl.dart';
//
//
// class BannerSlider extends StatefulWidget {
//   const BannerSlider({Key? key}) : super(key: key);
//
//   @override
//   _BannerSliderState createState() => _BannerSliderState();
// }
//
// class _BannerSliderState extends State<BannerSlider>  {
//   Duration _duration = const Duration(milliseconds: 3000);
//   Timer? _autoSlideTimer;
//   int _currentIndex = 0;
//   double initialX = 0;
//   bool isSwiping = true;
//
//   @override
//   void initState() {
//     super.initState();
//     Provider.of<GetAllUpcomingEventsprovider>(context, listen: false).FetchMyUpcomingEventsDetails();
//     startAutoSlide();
//     _startAutoBannerSlide();
//   }
//
//   @override
//   void dispose() {
//     _autoSlideTimer?.cancel();
//     super.dispose();
//   }
//
//   void startAutoSlide() {
//     _autoSlideTimer?.cancel();
//     _autoSlideTimer = Timer.periodic( const Duration(seconds: 5), (timer) {
//       if (mounted) {
//         setState(() {
//           final provider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
//           if (provider.banners.isNotEmpty) {
//             _currentIndex = (_currentIndex + 1) % provider.banners.length;
//           }
//         });
//       }
//     });
//   }
//
//   void _startAutoBannerSlide() {
//     if (mounted) {
//       Future.doWhile(() async {
//         await Future.delayed(const Duration(seconds: 5));
//
//         if (mounted) {
//           final bannerProvider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
//           if (bannerProvider.banners.isNotEmpty) {
//             setState(() {
//               _currentIndex = (_currentIndex + 1) % bannerProvider.banners.length;
//             });
//           }
//         }
//         return true;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<GetAllUpcomingEventsprovider>(
//       builder: (context, provider, child) {
//         if (provider.isLoading) {
//           return  SizedBox(
//             height: 250,
//             child: Shimmer.fromColors(
//               baseColor: Colors.grey[300]!,
//               highlightColor: Colors.grey[100]!,
//               child: Container(
//                 width: double.infinity,
//                 height: 250,
//                 color: Colors.white,
//               ),
//             ),
//           );
//         } else if (provider.getallupcomingevents.isEmpty) {
//           return const SizedBox.shrink();
//         }
//         return Transform.translate(
//           offset: const Offset(0, 1),
//           child: Center(
//             child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 500),
//                   transitionBuilder: (Widget child, Animation<double> animation) {
//                     return FadeTransition(opacity: animation, child: child);
//                   },
//                   child: GestureDetector(
//                     key: ValueKey<int>(_currentIndex),
//                     onPanStart: (details) {
//                       initialX = details.localPosition.dx;
//                       isSwiping = false;
//                     },
//                     onPanUpdate: (details) {
//                       if (isSwiping) return;
//                       if ((details.localPosition.dx - initialX).abs() > 20) {
//                         setState(() {
//                           if (details.localPosition.dx > initialX) {
//                             _currentIndex = (_currentIndex - 1 + provider.banners.length) % provider.banners.length;
//                           } else {
//                             _currentIndex = (_currentIndex + 1) % provider.banners.length;
//                           }
//                           isSwiping = true;
//                         });
//                         startAutoSlide();
//                       }
//                     },
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(1),
//                       child: Image.network(
//                         Baseurl.imageurl + provider.banners[_currentIndex],
//                         key: ValueKey<int>(_currentIndex),
//                         fit: BoxFit.cover,
//                         width: double.infinity,
//                         height: 250,
//                         loadingBuilder: (context, child, loadingProgress) {
//                           if (loadingProgress == null) return child;
//                           return  Shimmer.fromColors(
//                             baseColor: Colors.grey[300]!,
//                             highlightColor: Colors.grey[100]!,
//                             child: Container(
//                               width: double.infinity,
//                               height: 250,
//                               color: Colors.white,
//                             ),
//                           );;
//                         },
//                         errorBuilder: (context, error, stackTrace) {
//                           return const Center(child: Icon(Icons.image_not_supported));
//                         },
//                       ),
//                     ),
//                   ),
//                 ),
//                 if(provider.banners.length>1)
//                 Positioned(
//                   bottom: 10,
//                   child: AnimatedSmoothIndicator(
//                     activeIndex: _currentIndex,
//                     count: provider.banners.length,
//                     effect: const WormEffect(
//                       dotHeight: 8.0,
//                       dotWidth: 8.0,
//                       activeDotColor: Colors.orange,
//                       dotColor: Colors.grey,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }