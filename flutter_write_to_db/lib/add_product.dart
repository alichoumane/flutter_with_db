import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'config.dart';

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _controllerName = TextEditingController();
  final TextEditingController _controllerQuantity = TextEditingController();
  final TextEditingController _controllerPrice = TextEditingController();
  // used to retrieve the key later
  final EncryptedSharedPreferences _encryptedData =
      EncryptedSharedPreferences();
  // category names loaded from getCategories.php, shown in a dropdown
  List<String> _categories = [];
  String? _selectedCategory;
  // the below variable is used to display the progress bar when sending data
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    getCategories();
  }

  @override
  void dispose() {
    _controllerName.dispose();
    _controllerQuantity.dispose();
    _controllerPrice.dispose();
    super.dispose();
  }

  // loads the category names to fill the dropdown
  void getCategories() async {
    try {
      final url =
          Uri.http(baseURL, 'company_db_php_services/getCategories.php');
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List data = convert.jsonDecode(response.body);
        setState(() {
          _categories = data.map((c) => c['name'].toString()).toList();
        });
      }
    } catch (e) {
      print(e);
      update("can't load categories");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Add Product'),
          backgroundColor: Colors.blue,
          centerTitle: true,
        ),
        body: Center(
            child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _controllerName,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter Name',
                    ),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter name';
                      }
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _controllerQuantity,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))
                    ],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter Quantity',
                    ),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter quantity';
                      }
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _controllerPrice,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                    ],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter Price',
                    ),
                    validator: (String? value) {
                      if (value == null || double.tryParse(value) == null) {
                        return 'Please enter a valid price';
                      }
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    hint: const Text('Select Category'),
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                    items: _categories
                        .map((name) =>
                            DropdownMenuItem(value: name, child: Text(name)))
                        .toList(),
                    onChanged: (String? value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                    validator: (String? value) {
                      if (value == null) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              ElevatedButton(
                // prevent the user from sending another request while
                // the current request is being processed
                onPressed: _loading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          setState(() {
                            _loading = true;
                          });
                          addProduct(
                              update,
                              _controllerName.text.toString(),
                              int.parse(_controllerQuantity.text.toString()),
                              double.parse(_controllerPrice.text.toString()),
                              _selectedCategory!);
                        }
                      },
                child: const Text('Submit'),
              ),
              const SizedBox(height: 10),
              Visibility(
                  visible: _loading, child: const CircularProgressIndicator())
            ],
          ),
        )));
  }

  void update(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    setState(() {
      _loading = false;
    });
  }

// below function sends the product data and key using http post to the REST service
  void addProduct(Function(String text) update, String name, int quantity,
      double price, String categoryName) async {
    try {
      // we need to first retrieve and decrypt the key
      String myKey = await _encryptedData.getString('myKey');
      final url = Uri.http(baseURL, 'company_db_php_services/addProduct.php');
      final response = await http
          .post(url,
              headers: <String, String>{
                'Content-Type': 'application/json; charset=UTF-8',
              }, // convert the product data and key to a JSON object
              body: convert.jsonEncode(<String, dynamic>{
                'name': name,
                'quantity': quantity,
                'price': price,
                'category_name': categoryName,
                'key': myKey
              }))
          .timeout(const Duration(seconds: 10));
      update(response.body);
    } catch (e) {
      print(e);
      update("connection error");
    }
  }
}
