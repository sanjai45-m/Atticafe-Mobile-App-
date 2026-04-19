import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class Articlesdetailspage extends StatefulWidget {
   const Articlesdetailspage({super.key});

  @override
  State<Articlesdetailspage> createState() => _ArticlesdetailspageState();
}

class _ArticlesdetailspageState extends State<Articlesdetailspage> {
  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.001),
            child: Row(
              children: [
                Transform.translate(offset: const Offset(0,6),
                  child:  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon:  const Icon(Icons.arrow_back, color: Colors.black),
                  ),),
                SizedBox(width: width * 0.01,),
                Transform.translate(offset: const Offset(0,6),
                  child:Text(
                    "Blog Name",
                    style:  GoogleFonts.bricolageGrotesque( fontSize: width * 0.05,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF000000),),
                  ),),
              ],
            )
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        color: Colors.white,
        child: SingleChildScrollView(
          child: Padding(
            padding:  EdgeInsets.only(top: height * 0.02,bottom: height * 0.02,left: width * 0.05,right:width * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'Assets/ArticlesPage/blog.png',
                    width: mediaquery.width *0.99,
                    height: mediaquery.height * 0.25,
                    fit: BoxFit.cover,
                  ),
                ),
                 SizedBox(height: height * 0.02),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.01, vertical: height * 0.001),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Coffee Culture',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: width * 0.025,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                     Text(
                      'A Culinary Delight Beyond Coffee',
                      style: TextStyle(
                        fontSize:  Platform.isIOS ? width * 0.0515 : width * 0.052,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                     const Spacer(),
                    // Row(
                    //   children: [
                    //     InkWell(
                    //       onTap: () {
                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) => const Savedarticlespage(),
                    //           ),
                    //         );
                    //       },
                    //       child: Image.asset(
                    //         'Assets/ArticlesPage/save.png',
                    //         width: mediaquery.width * 0.07,
                    //         height: mediaquery.height * 0.05,
                    //       ),
                    //     ),
                    //     SizedBox(width: width * 0.03),
                    //     Image.asset(
                    //       'Assets/ArticlesPage/share.png',
                    //       width: mediaquery.width * 0.07,
                    //       height: mediaquery.height * 0.05,
                    //     ),
                    //      SizedBox(width: width * 0.02),
                    //   ],
                    // ),
                  ],
                ),
                 SizedBox(height: height * 0.01),
                Row(
                  children:  [
                    const CircleAvatar(
                      radius: 16,
                      backgroundImage: AssetImage('Assets/ProfilePage/profile.png'),
                    ),
                    SizedBox(width: width * 0.02),
                    Text(
                      'Karthick',
                      style: TextStyle(
                        fontSize: width * 0.042,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                 SizedBox(height: height * 0.02),
                 Text(
                  'Le Atti Cafe isn’t just about coffee—it’s about the perfect pairing. Our menu features a variety of delectable pastries, sandwiches, and gourmet snacks that complement every sip. Indulge in freshly baked croissants, artisanal desserts, and signature dishes that bring out the best of our café culture.',
                  style: TextStyle(
                    fontSize: width * 0.04,
                    color: const Color(0xFF686868),
                    height: height * 0.0018,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

  }
}
