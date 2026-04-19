import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/Reuse/consts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../Provider/StoreLocationProvider/city_details_provider.dart';
import '../../Provider/StoreLocationProvider/store_details_bycity_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../UrlConfig/baseurl.dart';
import '../LandingPage/landing_page.dart';
import 'franchise_bycity_page.dart';

class SelectCityScreen extends StatefulWidget {
  final bool isFromProfile;
  const SelectCityScreen({super.key, required this.isFromProfile});

  @override
  State<SelectCityScreen> createState() => _SelectCityScreenState();
}

class _SelectCityScreenState extends State<SelectCityScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<Getallcityloactionprovider>(context, listen: false)
          .FetchAllCityLoaction();
    });
  }

  Future<void> _handleBackNavigation() async {
    if (widget.isFromProfile) {
      Navigator.pop(context);
    } else {
      if (Commonmethod.storeAddresses.isEmpty) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LandingPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    final provider = Provider.of<Getallcityloactionprovider>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Transform.translate(
          offset: const Offset(-12, 0),
          child: Text(
            'Select City',
            style: AppTextStyles.title(
              fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.048,
            ),
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.03),
          child: Theme(data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
          ),child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            iconSize: width * 0.063,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: _handleBackNavigation,
          )),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (provider.getallcitylocation.isNotEmpty)
                Transform.translate(
                  offset: const Offset(-2, -8),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.001),
                    child: Text(
                      'CITIES',
                      style: AppTextStyles.body(
                        fontWeight: FontWeight.w500,
                        fontSize: DeviceUtils.isTablet(context) ? width * 0.02 : width * 0.035,
                        color: const Color(0xFFA9A9A9),
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                ),

              SizedBox(height: height * 0.001),
              Expanded(
                child: provider.isLoading
                    ? GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: width > 600 ? 4 : 3,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: provider.getallcitylocation.length,
                  itemBuilder: (context, index) {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: width * 0.4,
                        height: height * 0.1,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                )
                    : provider.getallcitylocation.isEmpty
                    ?Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: width * 0.8,
                        child: Image.asset(
                          'Assets/nodata.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                )
                    : GridView.builder(
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                    width > 600 ? 5 : 3,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: provider.getallcitylocation.length,
                  itemBuilder: (context, index) {
                    final citylocation = provider.getallcitylocation[index];
                    return GestureDetector(
                      onTap: () async {
                        final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
                        await _secureStorage.write(key: 'selectedLocationId', value: citylocation.locationId.toString());
                        Navigator.push(context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    ChangeNotifierProvider(
                                      create: (_) => StoreProviderBycity(),
                                      child: SelectStoreScreen(citylocation.locationId)
                                    ),
                            ));
                      },
                      child: Column(
                        children: [
                          SizedBox(
                            width:DeviceUtils.isTablet(context) ? width * 0.4: width * 0.4,
                            height:DeviceUtils.isTablet(context) ?height * 0.1: height * 0.1,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(DeviceUtils.isTablet(context)? 7: 5),
                              child: CachedNetworkImage(
                                imageUrl: Baseurl.imageurl + citylocation.locationImage,
                                fit: BoxFit.fill,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    color: Colors.white,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  color: Colors.grey[300],
                                  child: Icon(Icons.image_not_supported, size: width * 0.1, color: Colors.grey),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
