import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';

class DeleteCartPopup extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteCartPopup({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: mediaQuery.width,
                height: mediaQuery.height * 0.38,
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VerticalSpacing(heightFactor: 0.02),
                    Text(
                      "Clear Cart ?",
                      style: AppTextStyles.title(
                        fontSize: mediaQuery.width * 0.05,
                      ),
                    ),
                    SizedBox(height: mediaQuery.height * 0.015),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: mediaQuery.width * 0.035),
                      child: Container(
                        padding: EdgeInsets.all(mediaQuery.width * 0.04),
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
                          children: [
                            Image.asset(
                              "Assets/cart.png",
                              height: mediaQuery.height * 0.14,
                            ),
                            SizedBox(height: mediaQuery.height * 0.01),
                            Text(
                              "Are you sure you want to clear your cart ?",
                              textAlign: TextAlign.center,
                              style: AppTextStyles.title(
                                fontSize: mediaQuery.width * 0.04,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: mediaQuery.height * 0.015),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEBEBEB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            minimumSize: Size(
                                DeviceUtils.isTablet(context) ?  mediaQuery.width * 0.20:    mediaQuery.width * 0.25,
                                DeviceUtils.isTablet(context) ?mediaQuery.height * 0.04 :    mediaQuery.height * 0.05),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            "No",
                            style: AppTextStyles.title(
                              fontSize: mediaQuery.width * 0.045,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF2CE19),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            minimumSize: Size(
                                DeviceUtils.isTablet(context) ?  mediaQuery.width * 0.20:    mediaQuery.width * 0.25,
                                DeviceUtils.isTablet(context) ?mediaQuery.height * 0.04 :    mediaQuery.height * 0.05),
                            elevation: 0,
                          ),
                          onPressed: onDelete,
                          child: Text(
                            "Yes",
                            style: AppTextStyles.title(
                              fontSize: mediaQuery.width * 0.045,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
