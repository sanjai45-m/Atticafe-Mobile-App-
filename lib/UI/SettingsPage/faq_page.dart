import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Reuse/app_textstyle.dart';

class FAQPage extends StatefulWidget {
  const FAQPage({super.key});

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  final List<Map<String, String>> faqData = [
    {
      "question": "What are the store timings for Atti Café?",
      "answer": "Our store is open from 8 AM to 10 PM daily."
    },
    {
      "question": "How do I redeem my rewards?",
      "answer": "Go to the rewards section in your profile and tap on 'Redeem'."
    },
    {
      "question": "Can I modify my takeaway order after placing it?",
      "answer": "You can modify your order within 5 minutes of placing it."
    },
    {
      "question": "How can I contact customer support?",
      "answer": "Email us at support@atticafe.com"
    },
  ];

  late List<bool> _isExpandedList;

  @override
  void initState() {
    super.initState();
    _isExpandedList = List.generate(faqData.length, (index) => false); // All collapsed initially
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Color(0xffF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Transform.translate(
          offset: const Offset(-10, 0),
          child: Text(
            "FAQ",
            style: AppTextStyles.title(
              fontSize: mediaQuery.width * 0.050,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: List.generate(faqData.length, (index) {
            final faq = faqData[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.0),
              child: _buildFaqItem( mediaQuery,
                question: faq['question']!,
                answer: faq['answer']!,
                isExpanded: _isExpandedList[index],
                onTap: () {
                  setState(() {
                    _isExpandedList[index] = !_isExpandedList[index];
                  });
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFaqItem(Size size,{
    required String question,
    required String answer,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
      elevation: 7,
      shadowColor: Colors.white.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: AppTextStyles.body(
                      fontSize:  size.width * 0.035,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(width: size.width * 0.01),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                      height: size.height * 0.029,
                      width: size.width * 0.063,
                    decoration: BoxDecoration(
                      color: Color(0xffFFCE30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        isExpanded ? Icons.remove : Icons.add,
                        color: Colors.black,
                        size: size.width * 0.048,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   SizedBox(height: size.height * 0.024),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      answer,
                      style: AppTextStyles.body(
                        fontSize: size.width * 0.034,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                ],
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 500),
            ),
          ],
        ),
      ),
    );
  }
}
