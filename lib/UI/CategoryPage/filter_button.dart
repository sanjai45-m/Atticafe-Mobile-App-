import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';

class FilterButton extends StatelessWidget {
  final Size mediaQuery;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterButton({
    super.key,
    required this.mediaQuery,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: GestureDetector(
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppTextStyles.body(
              color: isSelected ? const Color(0xFFF36D27) : const Color(0xFF000000),
              fontWeight: FontWeight.w500,
              fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.016: mediaQuery.width * 0.034,
            ),
          ),
        ),
      ),
    );
  }
}