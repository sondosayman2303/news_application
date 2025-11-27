import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:news_project/core/resources/strings_manager.dart';
import 'package:news_project/model/category_model.dart';
import '../../core/remote/api_manager.dart';
import '../../core/resources/color_manager.dart';
import '../widgets/category_details_widget.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/home_widget.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CategoryModel? categoryModel;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ApiManager.getSources("sports");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isSearching ? _buildSearchAppBar() : _buildNormalAppBar(),
      drawer: _isSearching
          ? null
          : CustomDrawer(() {
        Navigator.pop(context);
        setState(() {
          categoryModel = null;
        });
      }),
      body: categoryModel == null
          ? HomeWidget(onCategoryClicked)
          : CategoryDetailsWidget(
        categoryModel!,
        isSearching: _isSearching,
        query: _searchController.text,
      ),

    );
  }


  AppBar _buildNormalAppBar() {
    return AppBar(
      title: Text(
        categoryModel == null
            ? StringsManager.home
            : categoryModel!.title,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            setState(() {
              _isSearching = true;
            });
          },
        )
      ],
    );
  }

  // AppBar
  AppBar _buildSearchAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: TextField(
        controller: _searchController,
        autofocus: true,
        style: const TextStyle(
          color: ColorManager.lightPrimaryColor,
        ),
        decoration:
        InputDecoration(
          prefixIcon: const Icon(
            Icons.search,
            color: ColorManager.lightPrimaryColor,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _isSearching = false;
              });
            },
            icon: const Icon(
                Icons.close,
                color: ColorManager.lightPrimaryColor),
          ),
          hintText: "Search...",
          hintStyle: const TextStyle(color: ColorManager.lightPrimaryColor),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16.0)),
            borderSide: BorderSide(color: Colors.grey),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        onChanged: (value) {
          print("Searching for: $value");
        },
      ),

    );
  }

  onCategoryClicked(CategoryModel newCategoryModel) {
    setState(() {
      categoryModel = newCategoryModel;
    });
  }
}