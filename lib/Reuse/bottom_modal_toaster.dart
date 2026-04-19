// import 'package:flutter/material.dart';
//
// class ModalToaster extends StatelessWidget {
//   const ModalToaster({super.key});
//
//   void showModal(BuildContext context) {
//     final mediaquery = MediaQuery.of(context).size;
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (BuildContext context) {
//         return GestureDetector(
//           onTap: () {
//             Navigator.of(context).pop();
//           },
//           behavior: HitTestBehavior.opaque,
//           child: Stack(
//             alignment: Alignment.center,
//             children: [
//               Positioned(
//                 bottom: 0,
//                 child: GestureDetector(
//                   onTap: () {},
//                   child: Container(
//                     width: mediaquery.width,
//                     height: mediaquery.height * 0.28,
//                     decoration: const BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
// }
