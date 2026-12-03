import 'package:flutter/material.dart';
import 'package:flutter_app_ecommerce/screen/home_screen.dart';
import 'package:flutter_app_ecommerce/utility/extensions.dart';
import 'package:provider/provider.dart';

import '../../../../widget/product_grid_view.dart';
import '../../utility/app_color.dart';
import 'provider/favorite_provider.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.favoriteProvider.loadFavoriteItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "Favorites",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColor.darkAccent,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Consumer<FavoriteProvider>(
          builder: (context, favoriteProvider, child) {
            if (favoriteProvider.favoriteProduct.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Text(
                    "No favorite items yet",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              );
            }
            return ProductGridView(items: favoriteProvider.favoriteProduct);
          },
        ),
      ),
    );
  }
}
