import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'articles_details_page.dart';

class ArticlesPage extends StatefulWidget {
   const ArticlesPage({super.key});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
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
              "Articles",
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
        color: Colors.white,
        child: Transform.translate(offset: const Offset(0, -5),
        child: ListView.builder(
          itemCount: 1,
          padding:  EdgeInsets.only(top: height * 0.03,bottom: height * 0.03,left: width * 0.03,right:width * 0.03),
          itemBuilder: (context, index) {
            return Padding(
              padding:  EdgeInsets.only(bottom: height * 0.002),
             child: InkWell(
               onTap:  () {
                 Navigator.push(
                   context,
                   MaterialPageRoute(
                     builder: (context) => const Articlesdetailspage(),
                   ),
                 );
               },
               child:  Card(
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
                                 'Karthick',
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
                               'Coffee Culture',
                               style: TextStyle(
                                 color: Colors.green,
                                 fontSize: width * 0.025,
                                 fontWeight: FontWeight.w600,
                               ),
                             ),
                           ),
                           SizedBox(height: height * 0.004),
                           Text(
                             'A Culinary Delight Beyond Coffee',
                             style:  TextStyle(
                               fontSize: width * 0.045,
                               fontWeight: FontWeight.bold,
                             ),
                           ),
                           SizedBox(height: height * 0.03),
                           // Text(
                           //   '6 minutes ago',
                           //   style: TextStyle(
                           //     color: Colors.grey,
                           //     fontSize: width * 0.03,
                           //   ),
                           // ),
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
                         // Transform.translate(offset: const Offset(45, 30),
                         //   child:  const Icon(Icons.more_horiz),)

                       ],
                     ),
                   ],
                 ),
               ),
             ),
             ),
            );
          },
        ),)
      ),
    );
  }
}


