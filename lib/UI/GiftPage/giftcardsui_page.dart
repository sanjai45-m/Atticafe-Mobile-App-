import 'package:atticafe/app_imports.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';

class GiftcardsuiPage extends StatelessWidget {
  final String image;
  final String name;
  final String balance;
  final bool isSelected;

  const GiftcardsuiPage({
    super.key,
    required this.image,
    required this.name,
    required this.balance,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final width = mediaQuery.size.width;
    final height = mediaQuery.size.height;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(8),

      height: height * 0.28,
      decoration: BoxDecoration(
        color: const Color(0xFF135838),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8.0,
            offset: Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Expanded(
            flex: 6,
            child: LayoutBuilder(
              builder: (_, constraints) => ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(13),
                  topRight: Radius.circular(13),
                ),
                child: Image.network(
                  Baseurl.imageurl + image,
                  fit: BoxFit.fill,
                  width: constraints.maxWidth,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding:
              const EdgeInsets.symmetric(vertical: 1.0, horizontal: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: AppTextStyles.title(
                            fontSize: width * 0.045,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 0.0),
                  SizedBox(
                    height: height * 0.038,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          balance,
                          style: AppTextStyles.title(
                            color: Colors.white,
                            fontSize: width * 0.065,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
