import 'package:blurrycontainer/blurrycontainer.dart';
import '../../app_imports.dart';

class UpdatedRewardBottomSheet extends StatelessWidget {
  final int loyaltyPoints;
  final double walletAmount;
  final double amountsperpoint;

  const UpdatedRewardBottomSheet({
    super.key,
    required this.loyaltyPoints,
    required this.walletAmount,
    required this.amountsperpoint,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        BlurryContainer(
          blur: 30,
          width: double.infinity,
          elevation: 0,
          color: const Color(0xFF4EAA88).withOpacity(0.20),
          borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.04)),
          padding: EdgeInsets.fromLTRB(
            width * 0.04,
            height * 0.12,
            width * 0.04,
            height * 0.03,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: height * 0.002,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: width * 0.05,
                        top: -height * 0.09,
                        child: Image.asset(
                          'Assets/stars.png',
                          width: width * 0.05,
                          height: width * 0.05,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        right: width * 0.02,
                        top: -height * 0.03,
                        child: Image.asset(
                          'Assets/stars.png',
                          width: width * 0.05,
                          height: width * 0.05,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -height * 0.02),
                  child: Text(
                    "Congrats on earning stars! Enjoy your Atti Cafe",
                    style: TextStyle(color: Colors.white, fontSize: width * 0.03),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: height * 0.0001),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: width * 0.012),
                        padding: EdgeInsets.symmetric(vertical: height * 0.005),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD2DAD7),
                          borderRadius: BorderRadius.circular(width * 0.014),
                          border: Border.all(
                            color: Colors.white,
                            width: 0.5,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(right: width * 0.05),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Transform.translate(
                                    offset: Offset(0, height * 0.012),
                                    child: Image.asset(
                                      'Assets/star.png',
                                      width: width * 0.065,
                                      height: width * 0.065,
                                    ),
                                  ),
                                  SizedBox(width: width * 0.02),
                                    Text(
                                    "Star Amount",
                                    style: TextStyle(
                                      fontSize: width * 0.032,
                                      color: Color(0xff778193),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: height * 0.005),
                              Transform.translate(
                                offset: Offset(width * 0.04, -height * 0.003),
                                child: Text(
                                  "1 Point = ₹$amountsperpoint",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: width * 0.012),
                        padding: EdgeInsets.symmetric(vertical: height * 0.005),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD2DAD7),
                          borderRadius: BorderRadius.circular(width * 0.014),
                          border: Border.all(
                            color: Colors.white,
                            width: 0.5,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(right: width * 0.05),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Transform.translate(
                                    offset: Offset(0, height * 0.012),
                                    child: Image.asset(
                                      'Assets/wall.png',
                                      width: width * 0.065,
                                      height: width * 0.065,
                                    ),
                                  ),
                                  SizedBox(width: width * 0.02),
                                   Text(
                                    "Wallet Amount",
                                    style: TextStyle(
                                      fontSize: width * 0.032,
                                      color: Color(0xff778193),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: height * 0.005),
                              Transform.translate(
                                offset: Offset(width * 0.03, -height * 0.003),
                                child: Text(
                                  "₹ ${walletAmount.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -height * 0.08,
          left: 0,
          right: 0,
          child: Center(
            child: CircleAvatar(
              radius: width * 0.18,
              backgroundColor: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Image.asset(
                    'Assets/vec.png',
                    width: width * 0.05,
                    height: width * 0.05,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: height * 0.009),
                  Text(
                    '$loyaltyPoints',
                    style: TextStyle(
                      fontSize: width * 0.082,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff26532E),
                    ),
                  ),
                  SizedBox(height: height * 0.007),
                  Text(
                    'Current Star\nBalance',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: width * 0.027, color: Colors.black),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -height * 0.16,
          right: width * 0.45,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: CircleAvatar(
              backgroundColor: Color(0xff484640),
              child:  Icon(Icons.close, color: Colors.white,size: width * 0.05,),
            ),
          ),
        ),
      ],
    );
  }
}