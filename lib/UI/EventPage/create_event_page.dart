import 'dart:io';

import 'package:atticafe/UI/CategoryPage/category_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Model/EventPageModel/create_event_model.dart';
import '../../Model/EventPageModel/get_booked_slots_model.dart';
import '../../Model/SelectStoreModel/select_store_model.dart';
import '../../Provider/EventPageProvider/create_event_provider.dart';
import '../../Provider/EventPageProvider/get_booked_slots_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import 'event_home_page.dart';
import 'event_without_productlist_page.dart';

class CreateEventScreen extends StatefulWidget {
  final int? customerid;
  const CreateEventScreen({super.key,  this.customerid});


  @override
  _CreateEventScreenState createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  int adultsCount = 0;
  int childrenCount = 0;
  int selectedDateIndex = 0;
  int selectedTimeCategory = 0;
  String selectedCategory = 'Morning';
  String? selectedTime;
  int? selectedSlotId;
  List<Store> storesList = [];
  int? selectedStoreId;
  int? customerid;
  String? selectedFormattedTime;
  String locationid = "";

  final Map<String, String> categoryIcons = {
    'Morning': 'Assets/EventPage/Mor.png',
    'Lunch': 'Assets/EventPage/Lun.png',
    'Dinner': 'Assets/EventPage/Din.png',
  };

  final TextEditingController eventTypeController = TextEditingController();
  final TextEditingController storeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    customerid = widget.customerid;
    fetchStores();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GetBookedSlotsProvider>(context, listen: false).getbookingslots = [];
    });
    eventTypeController.addListener(() {
      setState(() {});
    });
  }

  bool isFormValid() {
    return eventTypeController.text.isNotEmpty &&
        selectedStoreId != null &&
        selectedTime != null && adultsCount > 0;
  }

  void _setInitialCategory(Map<String, List<GetBookedSlots>> categorySlots) {
    final availableCategories = ['Morning', 'Lunch', 'Dinner']
        .where((category) => categorySlots[category]!.isNotEmpty)
        .toList();

    if (!availableCategories.contains(selectedCategory)) {
      setState(() {
        selectedCategory = availableCategories.isNotEmpty ? availableCategories.first : '';
      });
    }
  }

  Future<void>  _loadlocationd() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    locationid = (await _secureStorage.read(key: "selectedLocationId"))!;
    print(locationid);
  }

  Future<void> fetchStores() async {
   await _loadlocationd();
    final storeProvider = Provider.of<StoreProviderBycity>(context, listen: false);
    await storeProvider.fetchStoresByCity(int.parse(locationid));
    setState(() {
      storesList = storeProvider.stores;
    });
  }

  String formatAddress(StoreAddres address) {
    return [
      address.building,
      address.street,
      address.area,
      address.place,
      address.state,
      address.country,
      address.pincode
    ].where((field) => field.isNotEmpty).join(',');
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
              'Create New Event',
              style: AppTextStyles.title(
                fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.048,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.03),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              iconSize: width * 0.063,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () =>  Navigator.pushAndRemoveUntil(context,
                MaterialPageRoute(builder: (context) => const EventsHomeScreen(initialTabIndex: 1,)), (route) => false,
              )
            ),
          ),
        ),
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            height: MediaQuery.of(context).size.height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.02),
                    Text("Event Type", style: _titleStyle(mediaquery)),
                    SizedBox(height: height * 0.007),
                    _buildTextField(mediaquery,eventTypeController, "Enter Event Type"),

                    SizedBox(height: height * 0.01),
                    Text("Select Store", style: _titleStyle(mediaquery)),
                    SizedBox(height: height * 0.007),
                    _buildStoreDropdown(mediaquery),

                    SizedBox(height: height * 0.01),
                    _buildDateSelector(),

                    SizedBox(height: height * 0.01),
                    Text("Number of Guests", style: _titleStyle(mediaquery)),
                    _buildGuestCounter(mediaquery,"Select Adults", adultsCount, (value) => setState(() => adultsCount = value)),
                    _buildGuestCounter(mediaquery,"Select Children's", childrenCount, (value) => setState(() => childrenCount = value)),
                    SizedBox(height: height * 0.01),
                    _buildTimeSelector(mediaquery),
                    SizedBox(height: height * 0.01),
                    buildChooseProductCard(mediaquery),
                   Padding( padding: EdgeInsets.only(bottom:height * 0.1))
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: Platform.isIOS ? height * 0.09 :height * 0.08,
              color: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: DeviceUtils.isTablet(context) ?   width * 0.09 : width * 0.06),
                    child:     Container(
                      padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:5,right: DeviceUtils.isTablet(context) ?  180:5),
                      width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                      height:  DeviceUtils.isTablet(context) ? height * 0.04 : height * 0.0474,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (eventTypeController.text.trim().isEmpty || selectedTime == null || adultsCount == 0) {
                            FocusScope.of(context).unfocus();
                            await Future.delayed(const Duration(milliseconds: 200));
                            ToastService.showError(context,"Please fill all required event details.");
                            return;
                          }

                          final now = DateTime.now();
                          final selectedDate = DateTime(now.year, now.month, now.day + selectedDateIndex);
                          final formattedDate = DateFormat("yyyy-MM-dd").format(selectedDate);

                          final selectedStore = storesList.firstWhere((store) => store.storeId == selectedStoreId);
                          final img = selectedStore.storeIvs.first.image;
                          final formattedAddress = formatAddress(selectedStore.storeAddresses.first);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EventWithoutProductListPage(
                                  eventType: eventTypeController.text,
                                  storeId: selectedStoreId!,
                                  eventDate: formattedDate!,
                                  slotId:selectedSlotId!,
                                  adultCount: adultsCount,
                                  childCount: childrenCount,
                                  storeAddress: formattedAddress,
                                  slotTime: selectedFormattedTime!,image : img, customerid: widget.customerid!,
                              ),
                            ),
                          );
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor:  isFormValid()
                              ? const Color(0xFFFFCE30)
                              : Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(35),
                          ),
                          padding: EdgeInsets.symmetric(vertical: height * 0.004),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Proceed',
                              style: AppTextStyles.body(
                                fontSize:DeviceUtils.isTablet(context) ? width*0.020:width * 0.038,
                                fontWeight: FontWeight.w500,
                                color:  isFormValid()
                                    ?  Colors.black
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      )

    );
  }

  Widget _buildStoreDropdown(Size size,) {
    return SizedBox(
      height: size.height * 0.053,
      child: TextFormField(
        controller: storeController,
        readOnly: true,
        onTap: () => _showDropdownDialogForStores(size),
        style: TextStyle(
          fontSize:  DeviceUtils.isTablet(context) ? size.width * 0.028 : size.width * 0.034,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          hintText: "Select Store",
          suffixIcon: Icon(Icons.arrow_drop_down, color: Colors.black),
          contentPadding: DeviceUtils.isTablet(context) ? EdgeInsets.symmetric(vertical: size.height * 0.01, horizontal: size.width * 0.02) : EdgeInsets.symmetric(vertical: size.height * 0.018, horizontal: size.width * 0.023),
          hintStyle:  TextStyle(color: Color(0xFF999999), fontSize: DeviceUtils.isTablet(context) ? size.width * 0.028 : size.width * 0.034),
          filled: true,
          fillColor: const Color(0xffF6F6F6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  void _showDropdownDialogForStores(Size size,) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
          maxWidth:size.width
      )
          : null,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Select Store",
                  style: AppTextStyles.body(fontSize: size.width * 0.038,),
                ),
                 SizedBox(height: size.height * 0.001),
              ...storesList.map((store) => ListTile(
        visualDensity: VisualDensity(vertical: -3.5),
          title: Text(
            "${store.storeName} - ${store.storeAddresses.first.street}, ${store.storeAddresses.first.area}",
            style: TextStyle(
              fontSize: size.width * 0.04,
              color: Colors.black,
            ),
          ),
                onTap: () async {
                  setState(()  {
                    storeController.text = "${store.storeName} - ${store.storeAddresses.first.street}, ${store.storeAddresses.first.area}";
                    selectedStoreId = store.storeId;
                    selectedTime = null;
                    selectedSlotId = null;
                    selectedFormattedTime = null;
                  });
                  Navigator.pop(context);
                  final now = DateTime.now();
                  final selectedDate = DateTime(now.year, now.month, now.day + selectedDateIndex);
                  final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
                  await Provider.of<GetBookedSlotsProvider>(context, listen: false)
                      .getBookedSlotsByDate(formattedDate, store.storeId);
                  setState(() {});
                },
              )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(Size size,TextEditingController controller, String hint) {
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
      child: SizedBox(
        height: size.height * 0.053,
        child: TextFormField(
          controller: controller,
          style: TextStyle(
            fontSize:  DeviceUtils.isTablet(context) ? size.width * 0.028 : size.width * 0.034,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: DeviceUtils.isTablet(context) ? EdgeInsets.symmetric(vertical: size.height * 0.01, horizontal: size.width * 0.02) : EdgeInsets.symmetric(vertical: size.height * 0.01, horizontal: size.width * 0.02),
            hintStyle:  TextStyle(
              color: Color(0xFF999999),
              fontSize: DeviceUtils.isTablet(context) ? size.width * 0.028 : size.width * 0.034,
            ),
            filled: true,
            fillColor: const Color(0xffF6F6F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      )
    );
  }

  Widget _buildDateSelector() {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;
    DateTime now = DateTime.now();
    DateTime endDate = DateTime(now.year, now.month + 1, now.day);
    List<DateTime> allDates = [];

    for (DateTime date = now; date.isBefore(endDate.add(const Duration(days: 1))); date = date.add(Duration(days: 1))) {
      allDates.add(date);
    }

    List<String> dates = allDates.map((date) {
      String day = DateFormat('E').format(date);
      String dayNumber = DateFormat('dd').format(date);
      return "$day\n$dayNumber";
    }).toList();


    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose Date",
            style: _titleStyle(mediaquery)
          ),
          SizedBox(height:  height * 0.004),
          Container(
            height:  height * 0.06,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(dates.length, (index) {
                  bool isSelected = index == selectedDateIndex;
                  return GestureDetector(
                    onTap: () async {
                      setState(() {
                        selectedDateIndex = index;
                        selectedTime = null;
                        selectedSlotId = null;
                        selectedFormattedTime = null;
                      });

                      if (selectedStoreId != null) {
                        DateTime selectedDate = allDates[index];
                        String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

                        await Provider.of<GetBookedSlotsProvider>(context, listen: false)
                            .getBookedSlotsByDate(formattedDate, selectedStoreId!);

                        setState(() {});
                      } else {
                        Provider.of<GetBookedSlotsProvider>(context, listen: false).getbookingslots = [];
                        setState(() {});
                        ToastService.showError(context,"Please select a store first");
                      }
                    },

                    child: Container(
                      width: width * 0.125,
                      height: DeviceUtils.isTablet(context) ?  height*0.074 : height*0.06,
                      margin: EdgeInsets.symmetric(horizontal: width * 0.014,),
                      padding: EdgeInsets.symmetric(vertical: height * 0.01,),
                      decoration: BoxDecoration(
                        color: isSelected ? Color(0xFFFECF40) : Colors.white,
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: [
                       isSelected ?
                         BoxShadow(
                          color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ) : BoxShadow(color: Colors.white,)
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            dates[index].split("\n")[0],
                            style: AppTextStyles.body(
                              fontSize: DeviceUtils.isTablet(context) ?  width*0.024 : width*0.028,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height:  height * 0.001),
                          Text(
                            dates[index].split("\n")[1],
                            style: AppTextStyles.body(
                              fontSize: DeviceUtils.isTablet(context) ?  width*0.027 : Platform.isIOS ? width *0.032 : width*0.032,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestCounter(Size mediaquery, String title, int count, Function(int) onChange) {
    bool isTablet = DeviceUtils.isTablet(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.006),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.body(
              fontSize: isTablet ? mediaquery.width * 0.028 : mediaquery.width * 0.034,
              color: Color(0xff7E8392),
              fontWeight: FontWeight.w400,
            ),
          ),
          count == 0
              ? InkWell(
            onTap: () {
              triggerVibration();
              onChange(1); // Set count to 1 and trigger UI rebuild
            },
            child: Container(
                padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.063, vertical: mediaquery.height * 0.005),
              decoration: BoxDecoration(
                color: const Color(0xffFFE3D4),
                border: Border.all(color: const Color(0xffF36D27), width: mediaquery.width * 0.0035),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "ADD",
                style: AppTextStyles.body(
                  color: const Color(0xffF36D27),
                  fontSize: isTablet ? mediaquery.width * 0.028 : mediaquery.width * 0.035,
                ),
              ),
            ),
          )
              : Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? mediaquery.width * 0.0025 : mediaquery.width * 0.0001,
              vertical: mediaquery.height * 0.0001,
            ),
            decoration: BoxDecoration(
              color: const Color(0xffFFE3D4),
              border: Border.all(color: const Color(0xffF36D27), width: mediaquery.width * 0.0035),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  onTap: () {
                    triggerVibration();
                    if (count > 1) {
                      onChange(count - 1);
                    } else {
                      onChange(0); // Go back to "Add" view
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.remove, color: Colors.black, size: isTablet ? mediaquery.width * 0.035 : mediaquery.width * 0.05),
                  ),
                ),
                Container(
                  width: mediaquery.width * 0.06,
                  decoration: BoxDecoration(color: const Color(0xFFFFE9DD),
                      borderRadius: BorderRadius.circular(5)
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: AppTextStyles.body(
                        color: const Color(0xffF36D27),
                        fontSize: isTablet ? mediaquery.width * 0.03 : null,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    triggerVibration();
                    onChange(count + 1);
                  },
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.add, color: Colors.black, size: isTablet ? mediaquery.width * 0.035 : mediaquery.width * 0.05),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTimeSelector(Size mediaquery) {
    final slotProvider = Provider.of<GetBookedSlotsProvider>(context);
    final bookedSlots = slotProvider.getbookingslots;

    String formatTime(String rawTime) {
      final time = DateFormat("HH:mm:ss").parse(rawTime);
      return DateFormat("h:mm a").format(time);
    }

    final now = DateTime.now();
    final currentTime = TimeOfDay.now();
    final currentMinutes = currentTime.hour * 60 + currentTime.minute + 20;

    final isToday = selectedDateIndex == 0;

    List<GetBookedSlots> validSlots;

    if (isToday) {
      validSlots = bookedSlots.where((slot) {
        final hour = int.tryParse(slot.time.split(":")[0]) ?? 0;
        final minute = int.tryParse(slot.time.split(":")[1]) ?? 0;
        final slotMinutes = hour * 60 + minute;
        return slotMinutes >= currentMinutes;
      }).toList();
    } else {
      validSlots = bookedSlots;
    }

    Map<String, List<GetBookedSlots>> categorySlots = {
      'Morning': [],
      'Lunch': [],
      'Dinner': [],
    };

    for (var slot in validSlots) {
      final hour = int.tryParse(slot.time.split(":").first) ?? 0;

      if (hour >= 9 && hour < 12) {
        categorySlots['Morning']!.add(slot);
      } else if (hour >= 12 && hour < 18) {
        categorySlots['Lunch']!.add(slot);
      } else if (hour >= 18 && hour <= 23) {
        categorySlots['Dinner']!.add(slot);
      }
    }

    _setInitialCategory(categorySlots);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Choose Time", style: _titleStyle(mediaquery)),
          SizedBox(height: mediaquery.height * 0.01),

          Row(
            children: ['Morning', 'Lunch', 'Dinner']
                .where((category) => categorySlots[category]!.isNotEmpty)
                .map((category) {
              final isSelected = selectedCategory == category;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = category;
                    selectedTime = null;
                    selectedSlotId = null;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(right: mediaquery.width * 0.01),
                  padding: EdgeInsets.symmetric(
                    horizontal: Platform.isIOS ? mediaquery.width * 0.025 :mediaquery.width * 0.033,
                    vertical: mediaquery.height * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFC727) : const Color(0xFFF6F6F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DeviceUtils.isTablet(context) ?   Image.asset(
                        categoryIcons[category]!,
                        height: mediaquery.height * 0.02,
                        width: mediaquery.width * 0.05,
                        color: isSelected ? Colors.black : const Color(0xff7E8392),
                      ) : Image.asset(
                        categoryIcons[category]!,
                        height: mediaquery.height * 0.02,
                        width: mediaquery.width * 0.05,
                        color: isSelected ? Colors.black : const Color(0xff7E8392),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize:  DeviceUtils.isTablet(context) ?  mediaquery.width * 0.023 :  mediaquery.width * 0.035,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.black : const Color(0xff7E8392),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 8),
          if (slotProvider.isLoading)
            buildCustomCircularProgressIndicator()
          else if (bookedSlots.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  "No slots available for the selected date",
                  style: TextStyle(
                    fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.025 : mediaquery.width * 0.037,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            )
          else if (categorySlots[selectedCategory] == null && categorySlots[selectedCategory]!.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    "No slots available in this time range.",
                    style: TextStyle(
                      fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.025 : mediaquery.width * 0.037,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categorySlots[selectedCategory]!.length,
              gridDelegate: DeviceUtils.isTablet(context) ? const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.5,
              ) : const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 5,
                childAspectRatio: 2.8,
              ),
              itemBuilder: (context, index) {
                final slot = categorySlots[selectedCategory]![index];
                final bool isUnavailable = slot.available == 0;
                final bool isSelected = selectedTime == slot.time;

                return GestureDetector(
                  onTap: isUnavailable
                      ? null
                      : () {
                    setState(() {
                      if (selectedTime == slot.time) {
                        selectedTime = null;
                        selectedSlotId = null;
                        selectedFormattedTime = null;
                      } else {
                        selectedTime = slot.time;
                        selectedSlotId = slot.slotId;
                        selectedFormattedTime = formatTime(slot.time);
                      }
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isUnavailable
                          ? const Color(0xffFFE5E5)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isUnavailable
                            ? const Color(0xffFFE5E5)
                            : isSelected
                            ? const Color(0xffF36D27)
                            : const Color(0xFFF6F6F6),
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      formatTime(slot.time),
                      style: TextStyle(
                        color: isUnavailable
                            ? Colors.black
                            : isSelected
                            ? const Color(0xffF36D27)
                            : Colors.black87,
                        fontWeight: FontWeight.w400,
                        fontSize:  DeviceUtils.isTablet(context) ?  mediaquery.width * 0.026 :  mediaquery.width * 0.028,
                      ),
                    ),
                  ),
                );
              },
            )
        ],
      ),
    );
  }

  Widget buildChooseProductCard(Size mediaQuery) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Text content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Choose Products",
                style: _titleStyle(mediaQuery)
              ),
              const SizedBox(height: 4),
              Text(
                "Here You Can Order Products for\nyour Event.",
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),

          SizedBox(
            width: DeviceUtils.isTablet(context) ?  mediaQuery.width * 0.14 : mediaQuery.width * 0.2,
            height:  DeviceUtils.isTablet(context) ? mediaQuery.height * 0.037 : mediaQuery.height * 0.037,
            child: ElevatedButton(
              onPressed: () async {
                if (eventTypeController.text.trim().isEmpty || selectedTime == null || adultsCount == 0) {
                  FocusScope.of(context).unfocus();
                  await Future.delayed(const Duration(milliseconds: 200));
                  ToastService.showError(context,"Please fill all required event details.");
                  return;
                }

                final now = DateTime.now();
                final selectedDate = DateTime(now.year, now.month, now.day + selectedDateIndex);
                final formattedDate = DateFormat("yyyy-MM-dd").format(selectedDate);

                final selectedStore = storesList.firstWhere((store) => store.storeId == selectedStoreId);
                final isgst = selectedStore.isGSt;
               // final isgst = true;
                final img = selectedStore.storeIvs.first.image;
                final formattedAddress = formatAddress(selectedStore.storeAddresses.first);

                final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
                final firstCategoryId = categoryProvider.categories.isNotEmpty
                    ? categoryProvider.categories.first['categoryId']
                    : null;

                if (firstCategoryId == null) {
                  ToastService.showError(context, "No categories available.");
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BurgerPage(
                      categoryID: firstCategoryId,
                      isFromCreateEvent: true,
                      eventType: eventTypeController.text,
                      storeId: selectedStoreId!,
                      eventDate: formattedDate!,
                      slotId:selectedSlotId,
                      adultCount: adultsCount,
                      childCount: childrenCount,
                      storeAddress: formattedAddress,
                      slotTime: selectedFormattedTime,
                      isGst:isgst,image : img
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                    horizontal: 0, vertical: 0),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                  side: BorderSide(
                      color: isFormValid() ? const Color(0xFFF36D27) : Colors.grey.shade300,
                      width: mediaQuery.width * 0.004),
                ),
                elevation: 0,
              ),
              child: Text(
                'ADD',
                style: AppTextStyles.body(
                  fontSize: DeviceUtils.isTablet(context) ? mediaQuery.width * 0.034 : mediaQuery.width * 0.04 ,
                  color: isFormValid()
                    ? const Color(0xFFF36D27)
                    : Colors.grey.shade300,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _titleStyle(Size size,) {
    return AppTextStyles.body(fontSize:  DeviceUtils.isTablet(context) ? size.width*0.025 : size.width*0.035);
  }
}



