import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import 'provider_details_screen.dart';

class CustomerSearchScreen extends StatefulWidget {
  final String category;

  // REQUIRED → but CustomerHome sends category always, so OK
  const CustomerSearchScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  _CustomerSearchScreenState createState() => _CustomerSearchScreenState();
}

class _CustomerSearchScreenState extends State<CustomerSearchScreen> {
  Position? userPosition;
  bool loading = true;
  List<Map<String, dynamic>> providers = [];
  String sortOption = "distance";

  late String selectedCategory;

  final List<Map<String, String>> sortOptions = [
    {"value": "distance", "label": "Nearest"},
    {"value": "price_low", "label": "Price: Low to High"},
    {"value": "price_high", "label": "Price: High to Low"},
    {"value": "name", "label": "Name A → Z"},
  ];

  Future<void> _makePhoneCall(String phone) async {
    final url = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  Future<void> getUserLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() => userPosition = pos);
  }

  // ⭐ Load providers
  Future<void> loadAllProviders() async {
    await getUserLocation();

    try {
      QuerySnapshot snap;

      // CATEGORY FILTER
      if (selectedCategory != "all") {
        snap = await FirebaseFirestore.instance
            .collection("service_providers")
            .where("service_type", isEqualTo: selectedCategory)
            .where("isOnline", isEqualTo: true)
            .get();
      } else {
        snap = await FirebaseFirestore.instance
            .collection("service_providers")
            .where("isOnline", isEqualTo: true)
            .get();
      }

      List<Map<String, dynamic>> temp = [];

      for (var doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;

        if (data["latitude"] == null || data["longitude"] == null) continue;

        double distance = calculateDistance(
          userPosition!.latitude,
          userPosition!.longitude,
          data["latitude"],
          data["longitude"],
        );

        data["distance"] = distance;
        temp.add(data);
      }

      applySorting(temp);
      setState(() => providers = temp);
    } catch (e) {
      print("Error loading providers: $e");
    }

    setState(() => loading = false);
  }

  void applySorting(List<Map<String, dynamic>> list) {
    switch (sortOption) {
      case "distance":
        list.sort((a, b) => a["distance"].compareTo(b["distance"]));
        break;

      case "price_low":
        list.sort((a, b) =>
            int.parse(a["charges"]).compareTo(int.parse(b["charges"])));
        break;

      case "price_high":
        list.sort((a, b) =>
            int.parse(b["charges"]).compareTo(int.parse(a["charges"])));
        break;

      case "name":
        list.sort((a, b) => a["name"].compareTo(b["name"]));
        break;
    }
  }

  void openSortDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "Sort Providers",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: sortOptions.map((opt) {
            return ListTile(
              title: Text(opt["label"]!),
              trailing: sortOption == opt["value"]
                  ? const Icon(Icons.check_circle, color: Colors.blue)
                  : null,
              onTap: () {
                setState(() => sortOption = opt["value"]!);
                applySorting(providers);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  double calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371;
    double dLat = _deg2rad(lat2 - lat1);
    double dLon = _deg2rad(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.category; // <<< Important
    loadAllProviders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Find Service Providers",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.filter_list, color: Colors.white),
        onPressed: openSortDialog,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : providers.isEmpty
                ? const Center(
                    child: Text(
                      "No providers found",
                      style: TextStyle(fontSize: 17, color: Colors.black54),
                    ),
                  )
                : ListView.builder(
                    itemCount: providers.length,
                    itemBuilder: (_, index) {
                      final p = providers[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(18),

                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProviderDetailsScreen(provider: p),
                              ),
                            );
                          },

                          title: Text(
                            p["name"],
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "${p["service_type"]} • ₹${p["charges"]}\nPhone: ${p["phone"]}",
                              style: const TextStyle(
                                height: 1.5,
                                fontSize: 15,
                              ),
                            ),
                          ),

                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${p["distance"].toStringAsFixed(2)} km",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              IconButton(
                                icon: const Icon(Icons.call,
                                    color: Colors.blue, size: 22),
                                onPressed: () => _makePhoneCall(p["phone"]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}