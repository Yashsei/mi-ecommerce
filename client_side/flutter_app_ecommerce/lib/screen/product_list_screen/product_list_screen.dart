import 'package:flutter/material.dart';
import 'package:flutter_app_ecommerce/screen/home_screen.dart';
import 'package:flutter_app_ecommerce/screen/login_screen/login_screen.dart';
import 'package:flutter_app_ecommerce/screen/my_order_screen/my_order_screen.dart';
import 'package:flutter_app_ecommerce/screen/product_cart_screen/cart_screen.dart';
import 'package:flutter_app_ecommerce/screen/product_favorite_screen/favorite_screen.dart';
import 'package:flutter_app_ecommerce/screen/profile_screen/profile_screen.dart';
import 'package:flutter_app_ecommerce/utility/app_color.dart';
import 'package:flutter_app_ecommerce/utility/extensions.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';

import '../../../../models/user.dart';
import '../../../../utility/constants.dart';
import '../../../../widget/product_grid_view.dart';
import '../../core/data/data_provider.dart';
import 'components/category_selector.dart';
import 'components/custom_app_bar.dart';
import 'components/poster_section.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.dataProvider.getAllProducts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final Map<String, dynamic>? userJson = box.read(USER_INFO_BOX);
    final User? userLogged = userJson != null ? User.fromJson(userJson) : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColor.darkAccent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 26,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.person_2_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    userLogged?.name ?? 'Invitado',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Mis orders'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyOrderScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shopping_cart_outlined),
              title: const Text('My Cart'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.favorite_border_outlined),
              title: const Text('Favorite'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoriteScreen(),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.darkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    context.userProvider.logOutUser();
                    Get.offAll(const LoginScreen());
                  },
                  child: const Text('Logout', style: TextStyle(fontSize: 18)),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hello There",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              Text(
                "Let's get something?",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const PosterSection(),
              const SizedBox(height: 15),
              Text(
                "Top categories",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 15),
              Consumer<DataProvider>(
                builder: (context, dataProvider, child) {
                  return CategorySelector(categories: dataProvider.categories);
                },
              ),
              const SizedBox(height: 15),
              Consumer<DataProvider>(
                builder: (context, dataProvider, child) {
                  return ProductGridView(items: dataProvider.products);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
