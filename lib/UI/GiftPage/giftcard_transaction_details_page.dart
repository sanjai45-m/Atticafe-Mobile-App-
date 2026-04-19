import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words/number_to_words.dart';

import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';

class GiftcardTransactionDetailsPage extends StatelessWidget {
  final String transactionId;
  final String dateTime;
  final String amount;
  final String storeName;
  final String status;
  final String transactionType;

  const GiftcardTransactionDetailsPage({
    super.key,
    required this.transactionId,
    required this.dateTime,
    required this.amount,
    required this.storeName,
    required this.status,
    required this.transactionType, // Add to constructor
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;

    final isCredit = transactionType =='Credit';
    final icon = isCredit ? Icons.call_received : Icons.arrow_outward;
    final iconColor = isCredit ? Colors.green : Colors.red;
    final width = mediaQuery.width;
    final height = mediaQuery.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Align(
          alignment: Alignment.bottomLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Transaction Details',
                style: AppTextStyles.title(
                  fontSize: DeviceUtils.isTablet(context) ? width * 0.035 : width * 0.048,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '#$transactionId',
                style: TextStyle(
                    color: Color(0xff746A6A),
                    fontWeight: FontWeight.w400,
                    fontSize: width * 0.03
                ),
              ),
            ],
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.only(bottom: height * 0.014),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            iconSize: width * 0.063,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFFFFFFFF),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCredit ? const Color(0xFFDBFFE3) :const Color(0xFFFAD6D6),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:Colors.white,
                        child: Icon(
                          icon, // Use the dynamic icon
                          color:isCredit ?  const Color(0xFF00AA5B): const Color(0xFFFF0000), // Use the dynamic color
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 6),
                       Text(
                        "Amount", // Dynamic label
                        style: TextStyle(
                          fontSize: width * 0.034,
                          color: Color(0xff212529),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹$amount',
                    style: AppTextStyles.body(
                      fontSize: width * 0.07,
                      fontWeight: FontWeight.w600,
                      color:Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'RUPEES ${_amountInWords(amount)}ONLY',
                    style:  TextStyle(
                      fontSize: width * 0.028,
                      color: Color(0xff545246),
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Transaction ID
            const Text(
              'Transaction ID:',
              style: TextStyle(fontWeight: FontWeight.w400, color: Color(0xff746A6A),fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              '#$transactionId',
              style: AppTextStyles.body(fontSize: 12,fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            // Date & Time
            const Text(
              'Date & Time:',
              style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xff746A6A),fontSize: 12,),
            ),
            const SizedBox(height: 4),
            Text(
              dateTime,
              style: AppTextStyles.body(fontSize:12,fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            // Store name
            Text(
              isCredit ? 'From:' : 'To:', // Dynamic label
              style: const TextStyle(fontWeight: FontWeight.w400, color: Color(0xff746A6A),fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              storeName,
              style: AppTextStyles.body(fontSize: 12,fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // Example placeholder function
  String _amountInWords(String amount) {
    try {
      final intAmount = int.parse(amount.split('.')[0]); // Remove decimal part if any
      final words = NumberToWord().convert('en-in', intAmount).toUpperCase();
      return words;
    } catch (e) {
      return amount;
    }
  }

}
