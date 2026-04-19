import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';
import '../CategoryPage/category_page.dart';


class CategorySectionWidget extends StatelessWidget {
  const CategorySectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;
final tabletCheck = DeviceUtils.isTablet(context) ;
    return Consumer<CategoryProvider>(
      builder: (context, provider, child) {

        if (provider.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        int totalItems = provider.categories.length;
        int itemsPerSet = 8;
        int setsCount = (totalItems / itemsPerSet).ceil();
        double itemHeight =DeviceUtils.isTablet(context) ?  height * 0.17:height * 0.118;
        double rowSpacing =DeviceUtils.isTablet(context) ? height * 0.010:  height * 0.009;
        double columnSpacing =DeviceUtils.isTablet(context) ?width * 0.040 :width * 0.020;
        double setWidth =DeviceUtils.isTablet(context)  ?(width * 0.2 * 4) + (columnSpacing * 3) :(width * 0.2 * 4) + (columnSpacing * 3);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal:tabletCheck ? width * 0.05:width * 0.05,
                vertical: height * 0.01,
              ),
              child: Text(
                'Category',
                style:AppTextStyles.title(
                  fontSize:DeviceUtils.isTablet(context) ? width * 0.030 : width * 0.042,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal:DeviceUtils.isTablet(context)?width * 0.01: width * 0.04),
              child: SizedBox(
                height:DeviceUtils.isTablet(context) ? (itemHeight * 1.5) + rowSpacing:(itemHeight * 2) + rowSpacing ,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(setsCount, (setIndex) {
                      int startIdx = setIndex * itemsPerSet;
                      int endIdx = (startIdx + itemsPerSet).clamp(0, totalItems);
                      List categorySet = provider.categories.sublist(startIdx, endIdx);

                      return SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.vertical,
                        child: SizedBox(
                          width: setWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: List.generate(2, (rowIndex) {
                              int rowStartIdx = rowIndex * 4;
                              int rowEndIdx = (rowStartIdx + 4).clamp(0, categorySet.length);
                              if (rowStartIdx >= categorySet.length) {
                                return SizedBox(
                                  height: itemHeight + rowSpacing,
                                );
                              }
                              List rowItems = categorySet.sublist(rowStartIdx, rowEndIdx);

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: rowIndex == 0 ? rowSpacing : 0,
                                ),
                                child: SizedBox(
                                  height: itemHeight,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: List.generate(rowItems.length, (index) {
                                      final category = rowItems[index];
                                      return Padding(
                                        padding: EdgeInsets.only(right: columnSpacing),
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => BurgerPage(categoryID: category['categoryId']),
                                              ),
                                            );
                                          },
                                          child: ReUseWidgets().buildCategoryCard(
                                            category['categoryName'],
                                            Baseurl.imageurl + category['categoryImage'],
                                            width,
                                            height,
                                            context
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
