import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/order_service.dart';
import 'address_screen.dart';

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  Future<int> getStock(String productId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .get();
      if (doc.exists && doc.data()!.containsKey('stock')) {
        return (doc['stock'] as num).toInt();
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  double calculateTotal(List<DocumentSnapshot> docs) {
    double total = 0;
    for (var doc in docs) {
      total += (doc['price'] as num).toDouble() * (doc['quantity'] as num).toInt();
    }
    return total;
  }

  Future<bool> _checkUserAddress() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!doc.exists) return false;
    final data = doc.data();
    return data != null &&
        data.containsKey('address') &&
        (data['address'] as Map).isNotEmpty;
  }

  void _selectPaymentMethod() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.money),
              title: Text("Cash on Delivery"),
              onTap: () {
                Navigator.pop(context);
                _placeOrder("COD");
              },
            ),
            ListTile(
              leading: Icon(Icons.payment),
              title: Text("Online Payment"),
              onTap: () {
                Navigator.pop(context);
                _placeOrder("ONLINE");
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _placeOrder(String paymentMethod) async {
    try {
      await OrderService().placeOrder(paymentMethod: paymentMethod);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order placed ($paymentMethod)")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Cart"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("carts")
            .doc(uid)
            .collection("items")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          final total = calculateTotal(docs);
          if (docs.isEmpty) return Center(child: Text("Your cart is empty"));

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: docs.length,
                  itemBuilder: (_, index) {
                    final doc = docs[index];
                    final quantity = (doc['quantity'] as num).toInt();
                    final price = (doc['price'] as num).toDouble();

                    return FutureBuilder<int>(
                      future: getStock(doc.id),
                      builder: (_, stockSnap) {
                        final stock = stockSnap.data ?? 0;

                        return Card(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 4,
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                doc['imageUrl'],
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported),
                              ),
                            ),
                            title: Text(doc['name']),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("₹$price", style: TextStyle(fontWeight: FontWeight.bold)),
                                SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: IconButton(
                                        icon: Icon(Icons.remove),
                                        onPressed: quantity > 1
                                            ? () {
                                          FirebaseFirestore.instance
                                              .collection("carts")
                                              .doc(uid)
                                              .collection("items")
                                              .doc(doc.id)
                                              .update({'quantity': quantity - 1});
                                        }
                                            : null,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(quantity.toString()),
                                    SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: IconButton(
                                        icon: Icon(Icons.add),
                                        onPressed: quantity < stock
                                            ? () {
                                          FirebaseFirestore.instance
                                              .collection("carts")
                                              .doc(uid)
                                              .collection("items")
                                              .doc(doc.id)
                                              .update({'quantity': quantity + 1});
                                        }
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                                if (stock == 0)
                                  Text(
                                    "Out of stock",
                                    style: TextStyle(color: Colors.red, fontSize: 12),
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection("carts")
                                    .doc(uid)
                                    .collection("items")
                                    .doc(doc.id)
                                    .delete();
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: total > 0
                          ? () async {
                        final hasAddress = await _checkUserAddress();
                        if (!hasAddress) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddressScreen()),
                          );
                          return;
                        }
                        _selectPaymentMethod();
                      }
                          : null,
                      child: Text(
                        "Checkout ₹${total.toStringAsFixed(2)}",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
