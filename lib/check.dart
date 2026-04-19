// import 'package:flutter/material.dart';
//
// import 'UI/LandingPage/landing_page.dart';
//
//
//
// class GlobalNewNavbar extends StatefulWidget {
//   final int currentIndex;
//   final ValueChanged<int> onTap;
//
//   const GlobalNewNavbar({
//     Key? key,
//     required this.currentIndex,
//     required this.onTap,
//   }) : super(key: key);
//
//   @override
//   _GlobalNewNavbarState createState() => _GlobalNewNavbarState();
// }
//
// class _GlobalNewNavbarState extends State<GlobalNewNavbar> {
//   int _selectedIndex = 0;
//
//   final List<Map<String, String>> _navBarIcons = [
//     {'unselected': 'Assets/Navbar/home.png', 'selected': 'Assets/Navbar/homefilled.png'},
//     {'unselected': 'Assets/Navbar/mycart.png', 'selected': 'Assets/Navbar/mycartfilled.png'},
//     {'unselected': 'Assets/Navbar/orders.png', 'selected': 'Assets/Navbar/orderfilled.png'},
//     {'unselected': 'Assets/Navbar/wallet.png', 'selected': 'Assets/Navbar/walletfilled.png'},
//     {'unselected': 'Assets/Navbar/profile.png', 'selected': 'Assets/Navbar/profilefilled.png'},
//   ];
//
//   final List<String> _routes = [
//     '/dashboard',
//     '/mycart',
//     '/order',
//     '',
//     '/profile',
//   ];
//
//   final List<String> _labels = [
//     'Home',
//     'My Cart',
//     'Order',
//     'Wallet',
//     'Profile',
//   ];
//
//   void _onItemTapped(int index) {
//     if (index == _selectedIndex) {
//       return;
//     }
//
//     if (index >= 0 && index < _routes.length) {
//       final route = _routes[index];
//       final currentRoute = ModalRoute.of(context)?.settings.name;
//
//       if (route == '/dashboard' && currentRoute == '/dashboard') {
//         return;
//       }
//       if (route == '/dashboard' && currentRoute != '/dashboard') {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => LandingPage()),
//               (route) => false,
//         );
//       } else if (route == '/order') {
//         Navigator.pushNamed(context, route);
//       } else if (route.isNotEmpty && route != currentRoute) {
//         Navigator.pushReplacementNamed(context, route);
//       }
//
//       setState(() {
//         _selectedIndex = index;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       bottomNavigationBar: BottomAppBar(
//         shape: CircularNotchedRectangle(),
//         notchMargin: 8.0,
//         child: Container(
//           height: 60.0,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildNavItem(0),
//               _buildNavItem(1),
//               SizedBox(width: 48),
//               _buildNavItem(3),
//               _buildNavItem(4),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           _onItemTapped(2);
//         },
//         backgroundColor: Color(0xffF36D27),
//         child: Image.asset(
//           'Assets/Navbar/orders.png',
//           width: 24,
//           height: 24,
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(50),
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//     );
//   }
//
//   Widget _buildNavItem(int index) {
//     final isSelected = _selectedIndex == index;
//
//     return GestureDetector(
//       onTap: () => _onItemTapped(index),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Image.asset(
//             isSelected
//                 ? _navBarIcons[index]['selected']!
//                 : _navBarIcons[index]['unselected']!,
//             width: 24,
//             height: 24,
//           ),
//           Text(
//             _labels[index],
//             style: TextStyle(
//               fontSize: 12,
//               color: isSelected ? Colors.orange : Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
