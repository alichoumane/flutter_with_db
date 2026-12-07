import 'package:flutter/material.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'config.dart';

class ListCategories extends StatefulWidget {
  const ListCategories({super.key});

  @override
  State<ListCategories> createState() => _ListCategoriesState();
}

class _ListCategoriesState extends State<ListCategories> {
  List _categories = []; // holds the categories returned by the php script
  bool _loading = true; // used to display the progress bar

  @override
  void initState() {
    super.initState();
    getCategories();
  }

  // reads all categories from getCategories.php
  void getCategories() async {
    try {
      final url =
          Uri.http(baseURL, 'company_db_php_services/getCategories.php');
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        // the php script returns a JSON array
        _categories = convert.jsonDecode(response.body);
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
        title: const Text('Categories'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final c = _categories[index];
                return ListTile(
                  leading: Text('${c['cid']}'),
                  title: Text('${c['name']}'),
                );
              }),
    );
  }
}
