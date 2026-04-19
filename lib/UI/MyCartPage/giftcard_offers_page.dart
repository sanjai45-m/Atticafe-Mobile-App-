import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Provider/GiftCardProvider/get_giftcardby_customerid.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../app_imports.dart';
import '../PersonalDetailsPage/profile_setting_page.dart';


class GiftcardOffersPage extends StatefulWidget {
  final int customerId;
  final int? initialSelectedCardId;

  const GiftcardOffersPage({super.key, required this.customerId,this.initialSelectedCardId});

  @override
  _GiftcardOffersPageState createState() => _GiftcardOffersPageState();
}

class _GiftcardOffersPageState extends State<GiftcardOffersPage>
    with SingleTickerProviderStateMixin {
  int? selectedCardId;

  @override
  void initState() {
    super.initState();
    selectedCardId = widget.initialSelectedCardId;
    Future.microtask(() {
      final provider = Provider.of<GetGiftcardbyCustomerid>(context, listen: false);
      provider.getGiftcardbyCustomerid(widget.customerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context,null);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Transform.translate(
            offset: const Offset(-17, 0),
            child: Text(
              "Apply Coupon & Offers",
              style: AppTextStyles.title(
                fontSize: DeviceUtils.isTablet(context) ? width * 0.036 : width * 0.05,
              ),
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context,null)
          ),
        ),
        body: Container(
          color: Color(0xfff6f6f6),
          child: Consumer<GetGiftcardbyCustomerid>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return buildCustomCircularProgressIndicator();
              }
              if (provider.getgiftcardbycustid.isEmpty) {
                return const Center(child: Text("No Gift Cards found."));
              }

              return ListView.builder(
                itemCount: provider.getgiftcardbycustid.length,
                itemBuilder: (context, index) {
                  final card = provider.getgiftcardbycustid[index];
                  final isSelected = selectedCardId == card.giftCardId;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        if (selectedCardId == card.giftCardId) {
                          selectedCardId = null; // Just deselect visually
                        } else {
                          selectedCardId = card.giftCardId;
                          Navigator.pop(context, card); // Close with selected card
                        }
                      });
                    },


                    child: Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
                      elevation: 7,
                      shadowColor: Colors.white.withOpacity(0.5),
                      margin: EdgeInsets.symmetric(
                        horizontal: size.width * 0.035,
                        vertical: size.height * 0.009,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(size.width * 0.025),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(1),
                              child: Image.network(
                                Baseurl.imageurl + card.giftCardCategoryImage,
                                height: size.height * 0.06,
                                width: size.width * 0.2,
                                fit: BoxFit.fill,
                              ),
                            ),
                            SizedBox(width: size.width * 0.04),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    card.giftCardName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: size.width * 0.038,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: size.height * 0.006),
                                  Text(
                                    card.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: size.width * 0.032,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Checkbox(
                              value: selectedCardId == card.giftCardId,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              checkColor: Colors.white,
                              activeColor: Color(0xffEC6D26),
                              side: BorderSide(
                                color: Color(0xffE3E3E3)
                              ),
                              visualDensity: VisualDensity(vertical: -3, horizontal: -3),
                              onChanged: (value) {
                                setState(() {
                                  if (selectedCardId == card.giftCardId) {
                                    selectedCardId = null; // Just deselect visually
                                  } else {
                                    selectedCardId = card.giftCardId;
                                    Navigator.pop(context, card); // Close with selected card
                                  }
                                });
                              },


                            ),
                          ],
                        ),
                      ),
                    ),

                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

}
