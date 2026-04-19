import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../app_imports.dart';

class VegorNonVeg extends StatelessWidget {
  const VegorNonVeg({
    super.key,
    required this.productProvider,
    required this.addProductId,
    required this.mediaQuery,
  });

  final ProductProvider productProvider;
  final int addProductId;
  final Size mediaQuery;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        productProvider
            .products
            .firstWhere((test) =>
        test.productId ==
            addProductId)
            .isVeg
            ? Padding(
          padding:
          EdgeInsets.only(right: mediaQuery.width * 0.02),
          child:
          Image.asset(
            'Assets/CategoryPage/veg.png',
            width: mediaQuery.width * 0.04,
            height: mediaQuery.height * 0.02,
            color: const Color(0xFF29C310),
          ),
        )
            : Padding(
          padding:
          EdgeInsets.only(right: mediaQuery.width * 0.02),
          child:
          Image.asset(
            'Assets/CategoryPage/nonveg.png',
            width: mediaQuery.width * 0.04,
            height: mediaQuery.height * 0.02,
            color: const Color(0xFFF02828),
          ),
        ),
        SizedBox(
          width: mediaQuery
              .width *
              0.4,
          height: mediaQuery
              .height *
              0.03,
          child: ListView
              .builder(
            scrollDirection:
            Axis.horizontal,
            addRepaintBoundaries:
            true,
            addAutomaticKeepAlives:
            true,
            itemCount: productProvider
                .products
                .firstWhere((test) =>
            test.productId ==
                addProductId)
                .userRecTypeDetails
                .length,
            itemBuilder:
                (context,
                index) {
              final containerColor = index % 2 == 0
                  ? const Color(0xFFFBF0BB)
                  : const Color(0xFFBBE3FB);
              final recType = productProvider
                  .products
                  .firstWhere((test) => test.productId == addProductId)
                  .userRecTypeDetails[index];
              return Padding(
                padding:
                EdgeInsets.only(left: mediaQuery.width * 0.0001),
                child:
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: mediaQuery.width * 0.01,
                    vertical: mediaQuery.height * 0.0001,
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: containerColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Center(
                    child: Text(
                      recType.userRecTypeName,
                      style: AppTextStyles.body(fontSize: mediaQuery.width * 0.029, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}