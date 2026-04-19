import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Savedarticlespage extends StatefulWidget {
  const Savedarticlespage({super.key});

  @override
  _SavedarticlespageState createState() => _SavedarticlespageState();
}

class _SavedarticlespageState extends State<Savedarticlespage> {
  List<Map<String, dynamic>> savedArticles = [
    {
      'author': 'Ahmed Wajid',
      'category': 'Coffee Culture',
      'title': 'Pinnacle of Barista Cafe',
      'time': '6 minutes ago',
    },
    {
      'author': 'Ahmed Wajid',
      'category': 'Coffee Culture',
      'title': 'Pinnacle of Barista Cafe',
      'time': '6 minutes ago',
    },
  ];


  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.001),
          child: Row(
            children: [
              Transform.translate(
                offset: const Offset(0, 0),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                ),
              ),
              SizedBox(width: width * 0.01),
              Text(
                "Saved Articles",
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: width * 0.05,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF000000),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: savedArticles.isEmpty
            ? Column(
          children: [
            Padding(
              padding:  EdgeInsets.symmetric(horizontal: width * 0.05),
              child: Container(
                margin: EdgeInsets.symmetric(vertical: height * 0.01),
                padding: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: height * 0.013),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E4),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'Assets/ArticlesPage/article.png',
                          fit: BoxFit.cover,
                          width: width * 0.07,
                          height: width * 0.07,
                        ),
                        SizedBox(width: width * 0.03),
                        Text(
                          'Discover More Articles',
                          style: TextStyle(
                            fontSize: width * 0.04,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Image.asset(
                      'Assets/arrow.png',
                      width: mediaquery.width * 0.04,
                      height: mediaquery.height * 0.017,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: height * 0.15),
            Image.asset(
              'Assets/ArticlesPage/saved.png',
              height: height * 0.2,
              fit: BoxFit.contain,
            ),
            SizedBox(height: height * 0.027),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.1),
                child: Text(
                  "No Saved Articles Yet!",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: width * 0.0436,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -12),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.1),
                child: Text(
                  "Looks like you haven’t saved any articles yet. Start exploring and bookmark your favorite reads to find them here easily!",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: width * 0.038,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        )
            : Column(
          children: [
            InkWell(
              onTap: () {},
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: height * 0.01),
                  padding: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: height * 0.013),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E4),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'Assets/ArticlesPage/article.png',
                            fit: BoxFit.cover,
                            width: width * 0.07,
                            height: width * 0.07,
                          ),
                          SizedBox(width: width * 0.03),
                          Text(
                            'Discover More Articles',
                            style: TextStyle(
                              fontSize: width * 0.04,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Image.asset(
                        'Assets/arrow.png',
                        width: mediaquery.width * 0.04,
                        height: mediaquery.height * 0.017,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: height * 0.001,horizontal: width * 0.035),
                itemCount: savedArticles.length,
                itemBuilder: (context, index) {
                  final article = savedArticles[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: height * 0.001),
                    child: Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: Colors.white.withOpacity(0.5),
                      child: Padding(
                        padding: EdgeInsets.only(top: height * 0.02,bottom: height * 0.02,left: width * 0.02,right:width * 0.02 ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: mediaquery.width * 0.04,
                                        backgroundImage:  const AssetImage(
                                            'Assets/ProfilePage/profile.png'),
                                      ),
                                      SizedBox(width: width * 0.03),
                                      Text(
                                        article['author'],
                                        style:  TextStyle(
                                          fontSize: width * 0.04,
                                          fontWeight: FontWeight.w500
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: height * 0.02),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: width * 0.01, vertical: height * 0.001),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      article['category'],
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: width * 0.025,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: height * 0.004),
                                  Text(
                                    article['title'],
                                    style:  TextStyle(
                                      fontSize: width * 0.045,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: height * 0.03),
                                  Text(
                                    article['time'],
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: width * 0.03,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    'Assets/EventPage/eveimg.png',
                                    height: mediaquery.width * 0.30,
                                    width: mediaquery.width * 0.39,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Transform.translate(offset: const Offset(45, 30),
                                  child:  const Icon(Icons.more_horiz),)

                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



