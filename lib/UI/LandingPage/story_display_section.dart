import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_widgets.dart';
import '../BlogPage/articles_page.dart';


class StoriesSection extends StatelessWidget {
  final double width;
  final double height;
  final BuildContext context;

  const StoriesSection({
    Key? key,
    required this.width,
    required this.height,
    required this.context,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -45),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: width * 0.04, vertical: height * 0.01),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Explore Our Stories',
                  style: AppTextStyles.title(
                    fontSize:DeviceUtils.isTablet(context) ? width * 0.02 :  width * 0.05,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ArticlesPage()));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 30, horizontal: 20),
                    child: Text(
                      'Discover More',
                      style: AppTextStyles.body(
                        fontSize:DeviceUtils.isTablet(context) ? width * 0.02 :  width * 0.035,
                        color: const Color(0xFFEC6D26),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -45),
            child: SizedBox(
              height: DeviceUtils.isTablet(context) ? height * 0.38 :  height * 0.42,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ReUseWidgets().buildStoriesCard(
                      'Assets/LandingPage/cafe.png', context, width, height),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
