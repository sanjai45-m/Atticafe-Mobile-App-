import 'package:atticafe/Reuse/consts.dart';

import '../../app_imports.dart';

class SectionWidget extends StatelessWidget {
  final Size mediaQuery;
  final String title;
  final Widget children;
  final bool hasFilters;

  const SectionWidget({
    super.key,
    required this.mediaQuery,
    required this.title,
    required this.children,
    required this.hasFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isOthersSection = title == "Others";

    if (isOthersSection && !hasFilters) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 0.99,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Orange Bar Row (no padding)
          Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF36D27),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                margin: EdgeInsets.only(
                  top: DeviceUtils.isTablet(context)
                      ? mediaQuery.height * 0.002
                      : mediaQuery.height * 0.008,
                ),
                height: DeviceUtils.isTablet(context)
                    ? mediaQuery.height * 0.022
                    : mediaQuery.height * 0.028,
                width: DeviceUtils.isTablet(context)
                    ? mediaQuery.width * 0.010
                    : mediaQuery.width * 0.010,
              ),

              Padding(
                padding: const EdgeInsets.only(top: 12,left: 10,),
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: mediaQuery.width * 0.038,
                  ),
                ),
              ),
            ],
          ),

          // Padded content
          Padding(
            padding: EdgeInsets.only(bottom: 10.0,top: 4,left: 15,),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: DeviceUtils.isTablet(context)
                      ? mediaQuery.height * 0.01
                      : mediaQuery.height * 0.01,
                ),
                children,
              ],
            ),
          ),
        ],
      ),
    );
  }

}