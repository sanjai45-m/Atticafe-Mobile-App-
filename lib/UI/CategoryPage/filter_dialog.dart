
import 'package:atticafe/UI/CategoryPage/section_button.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';
import '../../app_imports.dart';
import 'filter_button.dart';
import 'filter_icon_buttons.dart';
import 'others_button.dart';

class FilterDialog extends StatelessWidget {
  final Size mediaQuery;
  final String? selectedSortOption;
  final String? selectedVegFilter;
  final List<String> selectedOthers;
  final Function(String?) onSortOptionChanged;
  final Function(String?) onVegFilterChanged;
  final Function(String) onOthersFilterChanged;
  final VoidCallback onClearFilters;
  final VoidCallback onApplyFilters;

  const FilterDialog({
    super.key,
    required this.mediaQuery,
    required this.selectedSortOption,
    required this.selectedVegFilter,
    required this.selectedOthers,
    required this.onSortOptionChanged,
    required this.onVegFilterChanged,
    required this.onOthersFilterChanged,
    required this.onClearFilters,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: mediaQuery.width,
                height: mediaQuery.height * 0.65,
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mediaQuery.width * 0.05,
                          vertical: mediaQuery.height * 0.02,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                'Filter & Sorting',
                                style: AppTextStyles.body(
                                  fontSize: mediaQuery.width * 0.05,
                                ),
                              ),
                            ),
                            SizedBox(height: mediaQuery.height * 0.02),

                            // Sort by Section
                            SectionWidget(
                              mediaQuery: mediaQuery,
                              title: "Sort by",
                              hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                              children: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  FilterButton(
                                    mediaQuery: mediaQuery,
                                    label: 'Price - low to high',
                                    isSelected: selectedSortOption == 'Price - low to high',
                                    onTap: () {
                                      onSortOptionChanged('Price - low to high');
                                    },
                                  ),
                                  FilterButton(
                                    mediaQuery: mediaQuery,
                                    label: 'Price - high to low',
                                    isSelected: selectedSortOption == 'Price - high to low',
                                    onTap: () {
                                      onSortOptionChanged('Price - high to low');
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: mediaQuery.height * 0.02),

                            // Veg & Non Veg Preference Section
                            SectionWidget(
                              mediaQuery: mediaQuery,
                              title: "Veg & Non Veg Preference",
                              hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                              children: Row(
                                children: [
                                  FilterIconButtons(
                                    mediaQuery: mediaQuery,
                                    label: "Veg",
                                    isSelected: selectedVegFilter == "Veg",
                                    imagePath: 'Assets/CategoryPage/veg.png',
                                    onTap: () {
                                      onVegFilterChanged("Veg");
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  FilterIconButtons(
                                    mediaQuery: mediaQuery,
                                    label: "Non Veg",
                                    isSelected: selectedVegFilter == "Non Veg",
                                    imagePath: 'Assets/CategoryPage/nonveg.png',
                                    onTap: () {
                                      onVegFilterChanged("Non Veg");
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: mediaQuery.height * 0.02),

                            // Others Section
                            SectionWidget(
                              mediaQuery: mediaQuery,
                              title: "Others",
                              hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                              children: Wrap(
                                spacing: mediaQuery.width * 0.02,
                                runSpacing: mediaQuery.height * 0.01,
                                children: Provider.of<FilterProvider>(context)
                                    .filters
                                    .map((filter) {
                                  return OthersButton(
                                    mediaQuery: mediaQuery,
                                    label: filter.filterName,
                                    isSelected: selectedOthers.contains(filter.filterName),
                                    onTap: () {
                                      onOthersFilterChanged(filter.filterName);
                                    },
                                  );
                                }).toList(),
                              ),
                            ),

                            SizedBox(height: mediaQuery.height * 0.02),
                          ],
                        ),
                      ),
                    ),
                    // Bottom Buttons
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEBEBEB),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 28),
                              elevation: 0,
                            ),
                            onPressed: onClearFilters,
                            child: Text(
                              'Clear Filter',
                              style: AppTextStyles.body(
                                fontSize: mediaQuery.width * 0.043,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(width: mediaQuery.width * 0.01),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF2CE19),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 25),
                              elevation: 0,
                            ),
                            onPressed: onApplyFilters,
                            child: Text(
                              'Apply Filter',
                              style: AppTextStyles.body(
                                fontSize: mediaQuery.width * 0.043,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Close Button
            Positioned(
              top: mediaQuery.height * 0.25,
              left: (mediaQuery.width / 2) - 25,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}