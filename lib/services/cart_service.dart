import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add product to cart or increment quantity
  Future<void> addToCart(Product product, {int quantity = 1}) async {
    String uid = _auth.currentUser!.uid;

    DocumentReference cartRef = _db
        .collection("carts")
        .doc(uid)
        .collection("items")
        .doc(product.id);

    DocumentSnapshot doc = await cartRef.get();

    // Fetch stock from products collection
    DocumentSnapshot productDoc =
    await _db.collection('products').doc(product.id).get();
    int stock = (productDoc.exists ? productDoc['stock'] as int : 0);

    if (doc.exists) {
      int currentQuantity = (doc['quantity'] as int);
      int newQuantity = currentQuantity + quantity;
      if (newQuantity > stock) newQuantity = stock;
      await cartRef.update({'quantity': newQuantity});
    } else {
      await cartRef.set({
        "name": product.name,
        "price": product.price,
        "imageUrl": product.imageUrl,
        "quantity": (quantity > stock ? stock : quantity),
        "productId": product.id,
      });
    }
  }

  // Remove product from cart
  Future<void> removeFromCart(String productId) async {
    String uid = _auth.currentUser!.uid;
    await _db
        .collection("carts")
        .doc(uid)
        .collection("items")
        .doc(productId)
        .delete();
  }

  // Update quantity in cart (increment or decrement)
  Future<void> updateQuantity(String productId, int quantity) async {
    String uid = _auth.currentUser!.uid;
    DocumentReference cartRef =
    _db.collection("carts").doc(uid).collection("items").doc(productId);

    DocumentSnapshot productDoc =
    await _db.collection('products').doc(productId).get();
    int stock = (productDoc.exists ? productDoc['stock'] as int : 0);

    if (quantity <= stock && quantity > 0) {
      await cartRef.update({'quantity': quantity});
    }
  }
}
