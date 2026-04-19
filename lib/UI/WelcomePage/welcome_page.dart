import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../LoginPage/login_page.dart';


class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration:  const Duration(milliseconds: 1500),
      vsync: this,
    );

    Future.delayed( const Duration(seconds: 1), () {
      setState(() {
        _showButton = true;
        _controller.forward();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
   final height = mediaquery.height;
   final width = mediaquery.width;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'Assets/welcome.png',
            fit: BoxFit.cover,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding:  EdgeInsets.symmetric(horizontal: width * 0.06,vertical: height*0.002),
                child: FadeScaleTransition(
                  animation: _controller,
                  child: _showButton
                      ? ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoginPage(onCompleted: () async {
                            final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                            await _secureStorage.write(key: 'isFirstVisit', value: false.toString());
                          }),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding:  EdgeInsets.symmetric(vertical: height*0.009),
                      elevation: 0,
                      minimumSize: const Size(0, 0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                         SizedBox(width: width * 0.01),
                        Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: width * 0.042,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                      :  const SizedBox.shrink(),
                ),
              ),
               SizedBox(height: height*0.02),
            ],
          ),
        ],
      ),
    );
  }
}