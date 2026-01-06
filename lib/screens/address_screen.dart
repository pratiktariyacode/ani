import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddressScreen extends StatefulWidget {
  @override
  _AddressScreenState createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController homeController = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  TextEditingController pinController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  String uid = FirebaseAuth.instance.currentUser!.uid;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      homeController.text = data['address']?['home'] ?? '';
      streetController.text = data['address']?['street'] ?? '';
      cityController.text = data['address']?['city'] ?? '';
      stateController.text = data['address']?['state'] ?? '';
      countryController.text = data['address']?['country'] ?? '';
      pinController.text = data['address']?['pin'] ?? '';
      phoneController.text = data['phone'] ?? '';
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'address': {
          'home': homeController.text.trim(),
          'street': streetController.text.trim(),
          'city': cityController.text.trim(),
          'state': stateController.text.trim(),
          'country': countryController.text.trim(),
          'pin': pinController.text.trim(),
        },
        'phone': phoneController.text.trim(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Address saved successfully")),
      );
      Navigator.pop(context); // return to CartScreen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Delivery Information")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: homeController,
                decoration: InputDecoration(labelText: "Home / Apartment"),
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: streetController,
                decoration: InputDecoration(labelText: "Street"),
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: cityController,
                decoration: InputDecoration(labelText: "City"),
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: stateController,
                decoration: InputDecoration(labelText: "State"),
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: countryController,
                decoration: InputDecoration(labelText: "Country"),
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: pinController,
                decoration: InputDecoration(labelText: "Pin / Zip Code"),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Phone Number"),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.isEmpty ? "Required" : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveAddress,
                child: Text("Save Address"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
