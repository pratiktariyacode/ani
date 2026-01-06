import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text("My Orders")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where("userId", isEqualTo: uid)
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final orders = snapshot.data!.docs;
          if (orders.isEmpty) return Center(child: Text("You have no orders yet."));

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final total = (order['total'] as num?)?.toDouble() ?? 0;
              final status = order['status']?.toString() ?? "Pending";
              final ts = order['createdAt'] as Timestamp?;
              final date = ts?.toDate() ?? DateTime.now();
              final formattedDate = DateFormat('dd MMM yyyy - hh:mm a').format(date);

              Color statusColor = (status.toLowerCase() == "pending")
                  ? Colors.orange
                  : (status.toLowerCase() == "delivered")
                  ? Colors.green
                  : (status.toLowerCase() == "cancelled")
                  ? Colors.red
                  : Colors.grey;

              final List products = (order['items'] as List<dynamic>?) ?? [];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                child: ExpansionTile(
                  title: Text("₹${total.toStringAsFixed(2)}",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(formattedDate),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text("Delete Order"),
                              content: Text("Are you sure you want to delete this order?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text("Delete", style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                          if (confirm) {
                            await FirebaseFirestore.instance
                                .collection("orders")
                                .doc(order.id)
                                .delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Order deleted")),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  children: products.map<Widget>((item) {
                    final Map<String, dynamic> product = Map<String, dynamic>.from(item);
                    return ListTile(
                      leading: Image.network(
                        product['imageUrl'] ?? '',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Icon(Icons.image_not_supported, size: 40),
                      ),
                      title: Text(product['name'] ?? ''),
                      subtitle: Text("Qty: ${product['quantity'] ?? 0}"),
                      trailing: Text("₹${(product['price'] as num?)?.toDouble() ?? 0}"),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
