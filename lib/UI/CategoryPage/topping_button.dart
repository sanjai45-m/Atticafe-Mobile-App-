import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../app_imports.dart';

class ToppingOption extends StatelessWidget {
  final Size mediaQuery;
  final String title;
  final String price;
  final bool isSelected;
  final Function(bool?) onSelect;

  const ToppingOption({
    super.key,
    required this.mediaQuery,
    required this.title,
    required this.price,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'Assets/CategoryPage/nonveg.png',
              width: mediaQuery.width * 0.04,
              height: mediaQuery.height * 0.02,
              color: Colors.red,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.body(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: isSelected ? const Color(0xFFF36D27) : Colors.black,
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          price,
          style: AppTextStyles.body(
            fontSize: 14,
            color: isSelected ? const Color(0xFFF36D27) : Colors.black54,
          ),
        ),
        Checkbox(
          value: isSelected,
          onChanged: onSelect,
          activeColor: const Color(0xFFF36D27),
        ),
      ],
    );
  }
}