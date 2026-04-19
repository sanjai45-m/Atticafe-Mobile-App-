import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';

class WalletCards extends StatelessWidget {
  final String name;
  final String cardNumber;
  final String balance;
  final String updateTime;
  final VoidCallback onAddCash;
  final VoidCallback onSettings;
  final VoidCallback onRefresh;
  final bool isSelected;
  final String totalamnt;
  final double giftamnt;

  const WalletCards({
    super.key,
    required this.name,
    required this.cardNumber,
    required this.balance,
    required this.updateTime,
    required this.onAddCash,
    required this.onSettings,
    required this.onRefresh,
    this.isSelected = false,
    required this.totalamnt,
    required this.giftamnt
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
            flex:5,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.asset(
                'Assets/WalletPage/wallet_cardss.png',
                fit: BoxFit.fill,
                height: height * 0.15,
                width: width * 0.9,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: width * 0.02, right: width * 0.18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    style: AppTextStyles.title(
                                      color: Colors.white,
                                      fontSize: width * 0.04,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: width * 0.01),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.024,
                                    vertical: height * 0.001,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00AA5B),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    "*$cardNumber",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: width * 0.026,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.002),
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          totalamnt,
                          style: GoogleFonts.bricolageGrotesque(
                            color: Colors.white,
                            height: 1.0,
                            fontSize: width * 0.05,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.007),
                      Text(
                        "WalletAmt $balance + GiftCard Amt ₹$giftamnt",
                        style: AppTextStyles.body(
                          color: Colors.white70,
                          fontSize: width * 0.022,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: height * 0.001),
                      Text(
                        updateTime,
                        style: AppTextStyles.body(
                          color: Colors.white70,
                          fontSize: width * 0.022,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: height * 0.03,
                  right: width * 0.04,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCE30),
                      padding: EdgeInsets.symmetric(horizontal: width * 0.025,),
                      minimumSize: Size(width * 0.15, height * 0.038  ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0
                    ),
                    onPressed: onAddCash,
                    child: Text(
                      "Add Cash",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: width * 0.033,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }
}
