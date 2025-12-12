import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ProviderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> provider;

  const ProviderDetailsScreen({super.key, required this.provider});

  @override
  _ProviderDetailsScreenState createState() => _ProviderDetailsScreenState();
}

class _ProviderDetailsScreenState extends State<ProviderDetailsScreen> {
  final AuthService _authService = AuthService();

  double userRating = 0.0;
  String reviewText = "";
  bool loading = false;

  Future<void> _callProvider(String phone) async {
    final Uri url = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> submitReview() async {
    if (userRating == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Please give a rating")));
      return;
    }

    setState(() => loading = true);

    String providerId = widget.provider["uid"];
    String userId = _authService.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection("reviews")
        .doc(providerId)
        .collection("items")
        .add({
      "rating": userRating,
      "comment": reviewText,
      "customerId": userId,
      "timestamp": FieldValue.serverTimestamp(),
    });

    await updateProviderRating(providerId);

    setState(() => loading = false);
    Navigator.pop(context);
  }

  Future<void> updateProviderRating(String providerId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("reviews")
        .doc(providerId)
        .collection("items")
        .get();

    double total = 0;
    int count = snapshot.docs.length;

    for (var doc in snapshot.docs) {
      total += doc["rating"];
    }

    double avg = total / count;

    await FirebaseFirestore.instance
        .collection("service_providers")
        .doc(providerId)
        .update({
      "average_rating": avg,
      "rating_count": count,
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          p["name"],
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                // ⭐ TOP PROVIDER CARD
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.blue.shade200,
                          blurRadius: 10,
                          offset: Offset(0, 4))
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person,
                            size: 40, color: Colors.blue.shade600),
                      ),
                      SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p["service_type"],
                              style: TextStyle(
                                fontSize: 22,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "₹${p["charges"]}",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.yellowAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 10),

                            // ⭐ Online/Offline Badge
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: p["isOnline"]
                                        ? Colors.green
                                        : Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    p["isOnline"] ? "ONLINE" : "OFFLINE",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // ⭐ CALL CARD
                Container(
                  padding: EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3))
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Phone: ${p["phone"]}",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      ElevatedButton.icon(
                        onPressed: () => _callProvider(p["phone"]),
                        icon: Icon(Icons.call, size: 20),
                        label: Text("Call"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // ⭐ RATING SUMMARY
                Container(
                  padding: EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 35),
                      SizedBox(width: 10),
                      Text(
                        "${p["average_rating"]?.toStringAsFixed(1) ?? "0.0"}",
                        style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 10),
                      Text(
                        "(${p["rating_count"] ?? 0} reviews)",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 25),

                // ⭐ WRITE REVIEW
                Text("Write a Review",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                SizedBox(height: 12),

                RatingBar.builder(
                  minRating: 1,
                  itemCount: 5,
                  itemSize: 32,
                  itemBuilder: (context, _) =>
                      Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (value) => userRating = value,
                ),

                SizedBox(height: 12),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3))
                    ],
                  ),
                  child: TextField(
                    maxLines: 2,
                    decoration: InputDecoration(
                        hintText: "Write your review...",
                        border: InputBorder.none),
                    onChanged: (v) => reviewText = v,
                  ),
                ),

                SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: loading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text("Submit Review",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),

                SizedBox(height: 25),

                Text("All Reviews",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),

                // ⭐ REVIEWS LIST
                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection("reviews")
                      .doc(p["uid"])
                      .collection("items")
                      .orderBy("timestamp", descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData)
                      return Center(child: CircularProgressIndicator());

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text("No reviews yet.",
                            style: TextStyle(fontSize: 16)),
                      );
                    }

                    return Column(
                      children: docs.map((d) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 14),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 3))
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                child: Icon(Icons.person,
                                    color: Colors.blue),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("⭐ ${d["rating"]}",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    SizedBox(height: 4),
                                    Text(d["comment"] ?? "",
                                        style: TextStyle(fontSize: 15)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}