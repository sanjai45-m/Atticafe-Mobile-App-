import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../app_imports.dart';

class CustomizeOption extends StatelessWidget {
  final bool isSelected;
  final String image;
  final Size sizes;
  final String title;
  final String size;
  final String price;

  const CustomizeOption({
    super.key,
    required this.isSelected,
    required this.image,
    required this.sizes,
    required this.title,
    required this.size,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(
            left: sizes.width * 0.04,
            right: sizes.width * 0.04,
          ),
          padding: const EdgeInsets.all(6),
          decoration: isSelected
              ? BoxDecoration(
            border: Border.all(color: const Color(0xFFF36D27), width: 2),
            borderRadius: BorderRadius.circular(12),
          )
              : const BoxDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.network(
                    image,
                    width: sizes.width * 0.15,
                    height: sizes.height * 0.06,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: AppTextStyles.body(
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 1),
        RichText(
          text: TextSpan(
            text: size,
            style: AppTextStyles.body(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xffF36D27),
            ),
            children: [
              TextSpan(
                text: ' - ',
                style: AppTextStyles.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xffF36D27),
                ),
              ),
              TextSpan(
                text: price,
                style: AppTextStyles.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xffF36D27),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}