import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_service.dart';
import 'provider_home.dart';

class ProviderEditProfileScreen extends StatefulWidget {
  @override
  _ProviderEditProfileScreenState createState() =>
      _ProviderEditProfileScreenState();
}

class _ProviderEditProfileScreenState extends State<ProviderEditProfileScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  String name = "";
  String phone = "";
  String serviceType = "";
  String charges = "";

  double? latitude;
  double? longitude;
  bool isOnline = false;

  bool loading = false;
  bool fetching = true;

  final List<String> serviceTypes = [
    "AC Repair",
    "Plumber",
    "Electrician",
    "Carpenter",
    "Cleaning",
    "Painting",
    "Laundry",
    "Others",
  ];

  // 🔹 Load existing profile
  Future<void> loadProfile() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        setState(() => fetching = false);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection("service_providers")
          .doc(uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;

        name = (data["name"] ?? "").toString();
        phone = (data["phone"] ?? "").toString();
        serviceType = (data["service_type"] ?? "").toString().trim(); // FIXED
        charges = (data["charges"] ?? "").toString();
        latitude = (data["latitude"] is num) ? (data["latitude"] as num).toDouble() : null;
        longitude = (data["longitude"] is num) ? (data["longitude"] as num).toDouble() : null;
        isOnline = (data["isOnline"] == true);
      } else {
        // fallback: users collection
        final userDoc = await FirebaseFirestore.instance
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .get();

        if (userDoc.exists) {
          final d = userDoc.data()!;
          name = (d["name"] ?? "").toString();
          phone = (d["phone"] ?? "").toString();
          serviceType = (d["service_type"] ?? "").toString().trim(); // FIXED
          charges = (d["charges"] ?? "").toString();
        }
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    } finally {
      if (mounted) setState(() => fetching = false);
    }
  }

  // 🔹 Update provider location
  Future<void> updateLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enable location services")),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Location permission denied")),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission permanently denied. Open settings.")),
        );
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        latitude = pos.latitude;
        longitude = pos.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location updated")),
      );
    } catch (e) {
      debugPrint("updateLocation error: $e");
    }
  }

  // 🔹 Save profile
  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please update your location first")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw "User not authenticated";

      final Map<String, dynamic> providerPayload = {
        "uid": uid,
        "name": name.trim(),
        "phone": phone.trim(),
        "service_type": serviceType.trim(), // FIXED
        "charges": charges.trim(),
        "latitude": latitude,
        "longitude": longitude,
        "isOnline": isOnline,
        "updatedAt": FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection("service_providers")
          .doc(uid)
          .set(providerPayload, SetOptions(merge: true));

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({
            "name": providerPayload["name"],
            "phone": providerPayload["phone"],
            "service_type": providerPayload["service_type"],
            "charges": providerPayload["charges"],
            "role": "provider",
            "updatedAt": FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ProviderHome()),
        );
      }
    } catch (e) {
      debugPrint("saveProfile error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    if (fetching) {
      return Scaffold(
        appBar: AppBar(title: const Text("Edit Profile")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Edit Profile",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // UI: SAME AS YOUR VERSION, NOT MODIFIED

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    buildInputField(
                      label: "Name",
                      icon: Icons.person,
                      initialValue: name,
                      onChanged: (v) => name = v,
                      validator: (v) => v!.isEmpty ? "Enter name" : null,
                    ),

                    const SizedBox(height: 15),

                    buildInputField(
                      label: "Phone",
                      icon: Icons.phone,
                      initialValue: phone,
                      keyboard: TextInputType.phone,
                      onChanged: (v) => phone = v,
                      validator: (v) => v!.isEmpty ? "Enter phone" : null,
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      value: serviceType.isEmpty ? null : serviceType,
                      decoration: InputDecoration(
                        labelText: "Service Type",
                        prefixIcon:
                            Icon(Icons.home_repair_service, color: Colors.blue),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                      items: serviceTypes
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => serviceType = v ?? ""),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? "Select service type" : null,
                    ),

                    const SizedBox(height: 15),

                    buildInputField(
                      label: "Charges (₹)",
                      icon: Icons.currency_rupee,
                      initialValue: charges,
                      keyboard: TextInputType.number,
                      onChanged: (v) => charges = v,
                      validator: (v) => v!.isEmpty ? "Enter charges" : null,
                    ),

                    const SizedBox(height: 25),

                    ElevatedButton.icon(
                      onPressed: updateLocation,
                      icon: const Icon(Icons.my_location),
                      label: Text(latitude == null
                          ? "Update Location"
                          : "Location Updated ✓"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: loading ? null : saveProfile,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }

  // helper
  Widget buildInputField({
    required String label,
    required IconData icon,
    required String initialValue,
    required Function(String) onChanged,
    required FormFieldValidator<String> validator,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      validator: validator,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
      ),
    );
  }
}