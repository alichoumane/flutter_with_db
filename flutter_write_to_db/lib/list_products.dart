import 'package:flutter/material.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'config.dart';

class ListProducts extends StatefulWidget {
  const ListProducts({super.key});

  @override
  State<ListProducts> createState() => _ListProductsState();
}

class _ListProductsState extends State<ListProducts> {
  List _products = []; // holds the products returned by the php script
  bool _loading = true; // used to display the progress bar

  @override
  void initState() {
    super.initState();
    getProducts();
  }

  // reads all products from getProducts.php
  void getProducts() async {
    try {
      final url = Uri.http(baseURL, 'company_db_php_services/getProducts.php');
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        // the php script returns a JSON array
        _products = convert.jsonDecode(response.body);
      }
    } catch (e) {
      print(e);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('connection error')));
      }
    }
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final p = _products[index];
                return ListTile(
                  leading: Text('${p['pid']}'),
                  title: Text('${p['name']}'),
                  subtitle: Text(
                      'Category: ${p['category']}  -  Quantity: ${p['quantity']}  -  Price: \$${p['price']}'),
                );
              }),
    );
  }
}
