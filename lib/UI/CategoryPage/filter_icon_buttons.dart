import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';

class FilterIconButtons extends StatelessWidget {
  final Size mediaQuery;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String imagePath;

  const FilterIconButtons({
    super.key,
    required this.mediaQuery,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFADDCD) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFFE74C3C) : const Color(0xFFEFEFEF),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              imagePath,
              width: mediaQuery.width * 0.035,
              height: 16,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.body(
                color: isSelected ? const Color(0xFFF36D27) : const Color(0xFF000000),
                fontWeight: FontWeight.w500,
                fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.016: mediaQuery.width * 0.034,
              ),
            ),
          ],
        ),
      ),
    );
  }
}