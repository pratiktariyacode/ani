import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> placeOrder({required String paymentMethod}) async {
    // 1️⃣ Fetch cart items
    final cartSnapshot = await _db
        .collection("carts")
        .doc(uid)
        .collection("items")
        .get();

    if (cartSnapshot.docs.isEmpty) {
      throw Exception("Cart is empty");
    }

    // 2️⃣ Fetch user data (address + phone)
    final userDoc = await _db.collection("users").doc(uid).get();
    if (!userDoc.exists || !userDoc.data()!.containsKey('address')) {
      throw Exception("Delivery address missing");
    }

    final userData = userDoc.data()!;
    final deliveryAddress = userData['address'];
    final phone = userData['phone'];

    double total = 0;
    List<Map<String, dynamic>> items = [];

    // 3️⃣ Loop cart items
    for (var doc in cartSnapshot.docs) {
      final data = doc.data();

      final int quantity = (data['quantity'] as num).toInt();
      final double price = (data['price'] as num).toDouble();
      final String productId = data['productId'];

      total += price * quantity;

      items.add({
        "productId": productId,
        "name": data['name'],
        "price": price,
        "quantity": quantity,
        "imageUrl": data['imageUrl'],
      });

      // 4️⃣ Update stock safely
      final productRef = _db.collection("products").doc(productId);
      await _db.runTransaction((transaction) async {
        final productSnap = await transaction.get(productRef);
        if (!productSnap.exists) return;

        final int stock = (productSnap['stock'] as num).toInt();
        transaction.update(productRef, {
          'stock': max(stock - quantity, 0),
        });
      });
    }

    // 5️⃣ Create order
    await _db.collection("orders").add({
      "userId": uid,
      "items": items,
      "total": total,
      "status": "Pending",
      "paymentMethod": paymentMethod, // COD / ONLINE
      "deliveryAddress": deliveryAddress,
      "phone": phone,
      "createdAt": FieldValue.serverTimestamp(),
    });

    // 6️⃣ Clear cart
    for (var doc in cartSnapshot.docs) {
      await _db
          .collection("carts")
          .doc(uid)
          .collection("items")
          .doc(doc.id)
          .delete();
    }
  }
}
