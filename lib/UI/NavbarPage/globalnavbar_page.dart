import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../LandingPage/landing_page.dart';
import 'package:badges/badges.dart' as badges;

class GlobalNewNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showFab;

  const GlobalNewNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showFab = false,
  });

  final List<Map<String, String>> _navBarIcons = const [
    {'unselected': 'Assets/Navbar/home.png', 'selected': 'Assets/Navbar/homefilled.png'},
    {'unselected': 'Assets/Navbar/mycart.png', 'selected':'Assets/Navbar/mycartfilled.png'},
    {'unselected': 'Assets/Navbar/Orders.png', 'selected': 'Assets/Navbar/Orders.png'},
    {'unselected': 'Assets/Navbar/wallet.png', 'selected': 'Assets/Navbar/walletfilled.png'},
    {'unselected': 'Assets/Navbar/profile.png', 'selected': 'Assets/Navbar/profilefilled.png'},
  ];

  final List<String> _routes = const [
    '/dashboard',
    '/mycart',
    '/order',
    '/wallet',
    '/profile',
  ];

  final List<String> _labels = const [
    'Home',
    'My Cart',
    'Order',
    'wallet',
    'Profile',
  ];

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) {
      return;
    }

    if (index >= 0 && index < _routes.length) {
      final route = _routes[index];
      final currentRoute = ModalRoute.of(context)?.settings.name;

      if (route == '/dashboard' && currentRoute == '/dashboard') {
        return;
      }
      if (route == '/dashboard' && currentRoute != '/dashboard') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LandingPage()),
              (route) => false,
        );
      } else if (route == '/order') {
        Navigator.pushNamed(context, route);
      } else if (route.isNotEmpty && route != currentRoute) {
        Navigator.pushReplacementNamed(context, route);
      }
      onTap(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),],),
      child: BottomAppBar(
        height: mediaQuery.height * 0.076,
        padding:  EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.03),
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 5,
        elevation: 5,
        clipBehavior: Clip.none,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 0),
            _buildNavItem(context, 1),
            const SizedBox(width: 40),
            _buildNavItem(context, 3),
            _buildNavItem(context, 4),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index) {
    final mediaQuery = MediaQuery.of(context).size;
    final isSelected = currentIndex == index;
    final productcountprovider = Provider.of<ProductCountProvider>(context).productCount;

    return InkWell(
      onTap: () => _onItemTapped(context, index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding:  EdgeInsets.symmetric(horizontal:mediaQuery.width * 0.025, vertical: mediaQuery.height * 0.009),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            productcountprovider == null || productcountprovider.productCounts.isEmpty
                ? Image.asset(
              isSelected
                  ? _navBarIcons[index]['selected']!
                  : _navBarIcons[index]['unselected']!,
              width: mediaQuery.width * 0.06,
              height: mediaQuery.height * 0.03,
            )
                : badges.Badge(
              showBadge: index == 1,
              badgeStyle:  badges.BadgeStyle(
                padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.013, vertical: mediaQuery.height * 0.004),
              ),
              badgeAnimation: const badges.BadgeAnimation.rotation(
                  animationDuration: Duration(seconds: 1)),
              position: badges.BadgePosition.topEnd(top: -4, end: -6),
              badgeContent: Text(
                productcountprovider.productCounts.values.fold(0, (a, b) => a + b).toString(),
                style:  TextStyle(color: Colors.white, fontSize: mediaQuery.width * 0.025),
              ),
              child: Image.asset(
                isSelected
                    ? _navBarIcons[index]['selected']!
                    : _navBarIcons[index]['unselected']!,
                width: mediaQuery.width * 0.06,
                height: mediaQuery.height * 0.03,
              ),
            ),
            Text(
              _labels[index],
              style: TextStyle(
                fontSize: mediaQuery.width * 0.03,
                color: isSelected ? const Color(0xffF36D27) : const Color(0xff5E5F60),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GlobalNavbarWrapper extends StatelessWidget {
  final int currentIndex;
  final Widget child;

  const GlobalNavbarWrapper({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bool keyboardIsOpen = MediaQuery.of(context).viewInsets.bottom != 0;
    final mediaQuery = MediaQuery.of(context).size;
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: GlobalNewNavbar(
        currentIndex: currentIndex,
        onTap: (index) {},
        showFab: false,

      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniCenterDocked,
      floatingActionButton: Visibility(
        visible: !keyboardIsOpen,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: mediaQuery.width * 0.133,
              height: mediaQuery.height * 0.07,
              child: FloatingActionButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/order');
                },
                backgroundColor: Colors.transparent,
                shape: const CircleBorder(),
                child: ClipOval(
                  child: Image.asset(
                    'Assets/Navbar/Orders.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
             Positioned(
              bottom: -22,
              child: Text(
                "Orders",
                style: TextStyle(
                  fontSize: mediaQuery.width * 0.03,
                  color: const Color(0xff5E5F60),
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white.withOpacity(0.9),
    );
  }
}