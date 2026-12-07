import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'config.dart';

class AddCategory extends StatefulWidget {
  const AddCategory({super.key});

  @override
  State<AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<AddCategory> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _controllerName = TextEditingController();
  // used to retrieve the key later
  final EncryptedSharedPreferences _encryptedData =
      EncryptedSharedPreferences();
  // the below variable is used to display the progress bar when sending data
  bool _loading = false;

  @override
  void dispose() {
    _controllerName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Add Category'),
          backgroundColor: Colors.blue,
          centerTitle: true,
        ),
        body: Center(
            child: Form(
          key:
              _formKey, // key to uniquely identify the form when performing validation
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
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter name';
                      }
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              ElevatedButton(
                // we need to prevent the user from sending another request, while current
                // request is being processed
                onPressed: _loading
                    ? null
                    : () {
                        // disable button while loading
                        if (_formKey.currentState!.validate()) {
                          setState(() {
                            _loading = true;
                          });
                          addCategory(update, _controllerName.text.toString());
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

// below function sends the name and key using http post to the REST service
  void addCategory(Function(String text) update, String name) async {
    try {
      // we need to first retrieve and decrypt the key
      String myKey = await _encryptedData.getString('myKey');
      final url = Uri.http(baseURL, 'company_db_php_services/addCategory.php');
      final response = await http
          .post(url,
              headers: <String, String>{
                'Content-Type': 'application/json; charset=UTF-8',
              }, // convert the name and key to a JSON object
              body: convert
                  .jsonEncode(<String, String>{'name': name, 'key': myKey}))
          .timeout(const Duration(seconds: 10));
      // call the update function
      update(response.body);
    } catch (e) {
      print(e);
      update("connection error");
    }
  }
}
