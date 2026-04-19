import 'package:flutter/material.dart';

class ApplyOffersPage extends StatelessWidget {
  final List<Map<String, dynamic>> offers = [
    {
      'discount': '30% OFF',
      'color': Colors.orange,
      'image': 'Assets/OfferPage/off1.png'
    },
    {
      'discount': '30% OFF',
      'color': Colors.purple,
      'image': 'Assets/OfferPage/off2.png'
    },
    {
      'discount': '30% OFF',
      'color': Colors.green,
      'image': 'Assets/OfferPage/off3.png'
    },
    {
      'discount': '30% OFF',
      'color': Colors.redAccent,
      'image': 'Assets/OfferPage/off4.png'
    },
  ];

  ApplyOffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Apply Offers', style: TextStyle(color: Colors.black)),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(mediaQuery.width * 0.03),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: mediaQuery.width * 0.03),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          spreadRadius: 0,
                          blurRadius: 0.99,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Enter Coupon Code',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 60,
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.yellow,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 0, vertical: 0),
                            ),
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: offers.length,
              itemBuilder: (context, index) {
                final offer = offers[index];
                return SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    elevation: 3,
                    child: Row(
                      children: [
                        // Orange Side Container
                        Container(
                          width: 40,
                          decoration: BoxDecoration(
                            color: offer['color'],
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              bottomLeft: Radius.circular(10),
                            ),
                          ),
                          child: RotatedBox(
                            quarterTurns: -1,
                            child: Center(
                              child: Text(
                                offer['discount'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Offer Details Section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              const Text(
                                'JUPITER30',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Save ₹ 299 on this order using Jupiter Debit Card',
                                style:
                                    TextStyle(color: Colors.teal, fontSize: 11),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 9),
                                child: _dashedDivider(),
                              ),
                              const SizedBox(height: 1),
                              Transform.translate(
                                offset: const Offset(0, -6),
                                child: const Text(
                                  'Maximum discount up to ₹ 299 on order above ₹ 299',
                                  style: TextStyle(
                                      color: Colors.black54, fontSize: 11),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                '+ More',
                                style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: 1.0, top: 1),
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text(
                                    'Apply',
                                    style: TextStyle(color: Colors.orange),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    right: 8.0, bottom: 8),
                                child: Image.asset(
                                  offer['image'],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 14.0;
        const dashSpace = 8.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.grey.shade300),
              ),
            );
          }),
        );
      },
    );
  }
}
