import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Model/GiftcardModel/get_giftcardbyid_model.dart';
import '../../Model/GiftcardModel/giftcard_category_model.dart';
import '../../Provider/GiftCardProvider/get_giftcard_category_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../LandingPage/landing_page.dart';
import '../NavbarPage/globalnavbar_page.dart';
import 'giftcard_amount_page.dart';

class GiftCardsPage extends StatefulWidget {
  final bool fromWallet;
  final int? initialCategoryId;
  final int? initialGiftCardId;

  const GiftCardsPage({
    super.key,
    this.fromWallet = false,
    this.initialCategoryId,
    this.initialGiftCardId,
  });

  @override
  State<GiftCardsPage> createState() => _GiftCardsPageState();
}

class _GiftCardsPageState extends State<GiftCardsPage> {
  int? selectedCategoryId;
  String? selectedCategoryName;
  bool isLoadingData = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loaddata();
    });
  }

  Future<void> loaddata() async {
    final categoryProvider = Provider.of<GetGiftcardCategoryProvider>(context, listen: false);
    final giftCardProvider = Provider.of<GetGiftcardbyCatgeoryidProvider>(context, listen: false);

    setState(() {
      isLoadingData = true;
    });

    await categoryProvider.getGiftcardCategory();
    List<GiftCardCategoryModel> validCategories = [];

    for (var category in categoryProvider.getallgiftcardcategory) {
      await giftCardProvider.getGiftcardbyCatgeoryid(
        category.giftCardCategoryId,
        filterForWallet: widget.fromWallet,
      );

      List<GetGiftCardModel> filteredGiftCards = giftCardProvider.getgiftcardbyid;
      if (widget.fromWallet) {
        filteredGiftCards = filteredGiftCards
            .where((card) => card.isOwnUsage == true )
            .toList();
      }

      if (filteredGiftCards.isNotEmpty) {
        validCategories.add(category);
      }
    }

    categoryProvider.getallgiftcardcategory = validCategories;
    if (validCategories.isNotEmpty) {
      // final firstCategory = validCategories.first;
      // selectedCategoryId = firstCategory.giftCardCategoryId;
      // selectedCategoryName = firstCategory.giftCardCategoryName;
      //
      // await giftCardProvider.getGiftcardbyCatgeoryid(
      //   firstCategory.giftCardCategoryId,
      //   filterForWallet: widget.fromWallet,
      // );
      final initialCategory = validCategories.firstWhere(
            (cat) => cat.giftCardCategoryId == widget.initialCategoryId,
        orElse: () => validCategories.first,
      );

      selectedCategoryId = initialCategory.giftCardCategoryId;
      selectedCategoryName = initialCategory.giftCardCategoryName;

      await giftCardProvider.getGiftcardbyCatgeoryid(
        selectedCategoryId!,
        filterForWallet: widget.fromWallet,
      );

    }
    if (widget.initialGiftCardId != null) {
      final cards = giftCardProvider.getgiftcardbyid;
      final selectedIndex = cards.indexWhere((card) => card.giftCardId == widget.initialGiftCardId);

      if (selectedIndex > 0) {
        final selectedCard = cards.removeAt(selectedIndex);
        cards.insert(0, selectedCard);

        giftCardProvider.getgiftcardbyid = [...cards];
      }
    }

    setState(() {
      isLoadingData = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final categoryProvider = Provider.of<GetGiftcardCategoryProvider>(context);
    final giftCardProvider = Provider.of<GetGiftcardbyCatgeoryidProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(size.height * 0.30),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Container(
            color: Colors.white,
            child: Container(
              color: const Color(0xfffff7c3).withOpacity(0.2),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.03, vertical: size.height * 0.02),
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: size.height * 0.030),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: size.height * 0.030),
                      child: Text(
                        'Gift Cards',
                        style: AppTextStyles.title(
                          fontSize: size.width * 0.05,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(top: size.height * 0.03),
                      child: Container(
                        height: size.height * 0.06,
                        width: size.width * 0.19,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage('Assets/GiftPage/gifts.png'),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: isLoadingData
          ? buildCustomCircularProgressIndicator()
          :Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal:size.width * 0.05, vertical:size.height * 0.012),
            child: SizedBox(
              height: size.height * 0.046,
              child:  SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categoryProvider.getallgiftcardcategory.map((category) {
                    return Padding(
                      padding: EdgeInsets.only(right: size.width * 0.02),
                      child: _buildCategoryChip2(
                        size,
                        category.giftCardCategoryName ?? '',
                        categoryId: category.giftCardCategoryId,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child:  SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.05,vertical: size.width *0.002),
                child: giftCardProvider.getgiftcardbyid.isEmpty
                    ? Column(
                  children: [
                    SizedBox(height: size.height * 0.14),
                    Center(
                      child: Column(
                        children: [
                          Image.asset(
                            'Assets/gif.png',
                            height: size.height * 0.22,
                            width:  size.width * 0.8,
                          ),
                          SizedBox(height: size.height * 0.01),
                          Text(
                            'No Gift Cards were Added Yet!',
                            style: AppTextStyles.body(
                              fontSize: size.width * 0.033,
                              color: Color(0xff383A3E),
                              fontWeight: FontWeight.w500
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (selectedCategoryName != null)
                      _buildSectionTitle(size, selectedCategoryName!),
                    ...giftCardProvider.getgiftcardbyid.map((giftCard) {
                      return _buildGiftCardTile(
                        size,
                        giftCard.giftCardId,
                        giftCard.giftCardName,
                        giftCard.description,
                        giftCard.giftCardImage,
                        giftCard.minAmount,
                        giftCard.maxAmount,
                        context,
                      );
                    }).toList()
                  ],
                )
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip2(Size size, String label, {required int categoryId}) {
    final bool isSelected = categoryId == selectedCategoryId;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.003, vertical: size.height * 0.004),
      child: OutlinedButton(
        onPressed: () async {
          setState(() {
            selectedCategoryId = categoryId;
            selectedCategoryName = label;
          });
          final provider = Provider.of<GetGiftcardbyCatgeoryidProvider>(context, listen: false);
          await provider.getGiftcardbyCatgeoryid(categoryId,filterForWallet: widget.fromWallet,);
          setState(() {});
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: isSelected ? const Color(0xffF36D27) : Colors.black26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.025),
          backgroundColor: Colors.white,
        ),
        child: Text(
          label,
          style: AppTextStyles.body(
            fontWeight: FontWeight.w400,
            color: Colors.black,
            fontSize: size.width * 0.03,
          ),
        ),
      ),
    );
  }

  Widget _buildGiftCardTile(Size size,int giftCardId,String title, String subtitle, String imageName,int minamnt ,int maxamnt,BuildContext context) {
    return SizedBox(
      height: size.height * 0.16,
      width: size.width * 0.99,
      child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
          elevation: 7,
          shadowColor: Colors.white.withOpacity(0.5),
          margin: EdgeInsets.symmetric(vertical:size.height * 0.0055),
          child: Padding(padding: EdgeInsets.only(top:size.height * 0.003,bottom: size.height * 0.003,left:size.width * 0.020,right: size.width * 0.002),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: size.height * 0.13,
                    width: size.width * 0.42,
                    child: Image.network(
                      Baseurl.imageurl + imageName,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),

                Padding(
                  padding:  EdgeInsets.only(right: size.width * 0.006),
                  child: SizedBox(
                    width: size.width * 0.42,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: size.height * 0.01),
                              Text(
                                title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: size.width * 0.037,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: size.height * 0.004),
                              Text(
                                subtitle,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.black45,
                                  fontSize: size.width * 0.03,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(
                          height: size.height * 0.032,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GiftCardAmountPage(
                                    giftCardId: giftCardId,
                                    title: title,
                                    imageName: imageName, minAmount: minamnt, maxAmount: maxamnt,

                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: Colors.green, width: size.width * 0.004),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'ADD',
                              style: TextStyle(
                                fontSize: size.width * 0.04,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8,)
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
      ),
    );
  }

  Widget _buildSectionTitle(Size size,String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.0009,top: size.height *0.008),
      child: Text(
        title,
        style:AppTextStyles.title( fontSize:size.width * 0.04,
        ),
      ),
    );
  }
}