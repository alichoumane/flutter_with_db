import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'list_products.dart';
import 'list_categories.dart';
import 'add_product.dart';
import 'add_category.dart';

class Menu extends StatelessWidget {
  const Menu({super.key});

  // helper function to open a page
  void openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
              onPressed: () {
                // remove the key and go back to the login page
                final navigator = Navigator.of(context);
                EncryptedSharedPreferences()
                    .remove('myKey')
                    .then((success) => navigator.pop());
              },
              icon: const Icon(Icons.logout))
        ],
        title: const Text('Menu'),
        centerTitle: true,
        // the below line disables the back button on the AppBar
        automaticallyImplyLeading: false,
      ),
      body: Center(
          child: Column(children: [
        const SizedBox(height: 10),
        SizedBox(
            width: 200,
            child: ElevatedButton(
                onPressed: () => openPage(context, const ListProducts()),
                child: const Text('List Products'))),
        const SizedBox(height: 10),
        SizedBox(
            width: 200,
            child: ElevatedButton(
                onPressed: () => openPage(context, const ListCategories()),
                child: const Text('List Categories'))),
        const SizedBox(height: 10),
        SizedBox(
            width: 200,
            child: ElevatedButton(
                onPressed: () => openPage(context, const AddProduct()),
                child: const Text('Add Product'))),
        const SizedBox(height: 10),
        SizedBox(
            width: 200,
            child: ElevatedButton(
                onPressed: () => openPage(context, const AddCategory()),
                child: const Text('Add Category'))),
      ])),
    );
  }
}
