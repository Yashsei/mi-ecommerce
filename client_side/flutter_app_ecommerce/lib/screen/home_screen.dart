import 'package:flutter/material.dart';
import 'package:flutter_app_ecommerce/utility/extensions.dart';

import '../../../utility/app_data.dart';
import '../../../widget/page_wrapper.dart';
import '../utility/functions.dart';
import 'product_cart_screen/cart_screen.dart';
import 'product_favorite_screen/favorite_screen.dart';
import 'product_list_screen/product_list_screen.dart';
import 'profile_screen/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const List<Widget> screens = [
    ProductListScreen(),
    FavoriteScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int newIndex = 0;

  @override
  void initState() {
    super.initState();
    checkServerConnectivity();
  }

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      child: Scaffold(
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            if (index == 1) {
              context.favoriteProvider.loadFavoriteItems();
            }
            setState(() {
              newIndex = index;
            });
          },
          selectedIndex: newIndex,
          destinations: AppData.bottomNavBarItems
              .map(
                (item) => NavigationDestination(
                  icon: item.icon,
                  label: item.title,
                  selectedIcon: item.icon,
                ),
              )
              .toList(),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
        body: IndexedStack(index: newIndex, children: HomeScreen.screens),
      ),
    );
  }
}
