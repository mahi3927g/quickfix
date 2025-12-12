import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_service.dart';
import 'provider_home.dart';

class ProviderProfileScreen extends StatefulWidget {
  @override
  _ProviderProfileScreenState createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();

  String name = "";
  String serviceType = "";
  String charges = "";
  String phone = "";

  double? latitude;
  double? longitude;

  bool loading = false;

  // service type options (English) — uses same list elsewhere if needed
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

  // -------------------------------------------------------------
  //                       GET LOCATION
  // -------------------------------------------------------------
  Future<void> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // ask user to enable location
      await Geolocator.openLocationSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enable location services and try again")),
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
        const SnackBar(content: Text("Location permission denied permanently. Open app settings.")),
      );
      return;
    }

    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        latitude = pos.latitude;
        longitude = pos.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location captured")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not get location: $e")),
      );
    }
  }

  // -------------------------------------------------------------
  //                     SAVE PROFILE FIRESTORE
  // -------------------------------------------------------------
  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please get your location")));
      return;
    }

    setState(() => loading = true);

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Not authenticated")),
      );
      return;
    }

    final Map<String, dynamic> payload = {
      "uid": uid,
      "name": name.trim(),
      "phone": phone.trim(),
      "service_type": serviceType,
      "charges": charges.trim(),
      "latitude": latitude,
      "longitude": longitude,
      // Make provider visible immediately so customer search can find them.
      // ProviderHome toggle will still be able to change this later.
      "isOnline": true,
      "createdAt": FieldValue.serverTimestamp(),
    };

    try {
      // 1) save into service_providers collection (used by customer search)
      await FirebaseFirestore.instance
          .collection("service_providers")
          .doc(uid)
          .set(payload, SetOptions(merge: true));

      // 2) also update (or create) users collection document so user & provider data are aligned
      //    (if your app uses a 'users' collection to store profile/role info)
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({
            "name": payload["name"],
            "phone": payload["phone"],
            "role": "provider",
            "updatedAt": FieldValue.serverTimestamp(),
            // optionally store quick lookup fields
            "service_type": payload["service_type"],
            "charges": payload["charges"],
          }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully")),
      );

      // navigate to ProviderHome (same as before)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ProviderHome()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving profile: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // -------------------------------------------------------------
  //                          UI SECTION
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Provider Profile Setup",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // -------------------------------------------------------------
            //                         HEADER CARD
            // -------------------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade100,
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: const Icon(Icons.engineering,
                        color: Colors.blue, size: 34),
                  ),
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Text(
                      "Complete your profile to start getting requests instantly.",
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // -------------------------------------------------------------
            //                         FORM CARD
            // -------------------------------------------------------------
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 14,
                      offset: const Offset(0, 6))
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    buildTextField(
                      label: "Name",
                      icon: Icons.person,
                      onChanged: (v) => name = v,
                      validator: (v) => v!.isEmpty ? "Enter name" : null,
                    ),

                    const SizedBox(height: 18),

                    buildTextField(
                      label: "Phone",
                      icon: Icons.phone,
                      keyboard: TextInputType.phone,
                      onChanged: (v) => phone = v,
                      validator: (v) => v!.isEmpty ? "Enter phone" : null,
                    ),

                    const SizedBox(height: 18),

                    // -----------------------
                    // Service Type Dropdown
                    // -----------------------
                    DropdownButtonFormField<String>(
                      value: serviceType.isEmpty ? null : serviceType,
                      decoration: InputDecoration(
                        labelText: "Service Type",
                        prefixIcon: Icon(Icons.handyman, color: Colors.blue.shade700),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      items: serviceTypes.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(s),
                        );
                      }).toList(),
                      validator: (v) => (v == null || v.isEmpty) ? "Select service type" : null,
                      onChanged: (v) => setState(() => serviceType = v ?? ""),
                    ),

                    const SizedBox(height: 18),

                    buildTextField(
                      label: "Charges (₹)",
                      icon: Icons.currency_rupee,
                      keyboard: TextInputType.number,
                      onChanged: (v) => charges = v,
                      validator: (v) => v!.isEmpty ? "Enter charges" : null,
                    ),

                    const SizedBox(height: 24),

                    // -------------------------------------------------------------
                    //                      GET LOCATION BUTTON
                    // -------------------------------------------------------------
                    ElevatedButton.icon(
                      onPressed: getLocation,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        backgroundColor: Colors.blue.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.my_location, color: Colors.white),
                      label: Text(
                        latitude == null
                            ? "Get My Location"
                            : "Location Set ✔",
                        style: const TextStyle(color: Colors.white, fontSize: 17),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // -------------------------------------------------------------
            //                     SAVE PROFILE BUTTON
            // -------------------------------------------------------------
            ElevatedButton(
              onPressed: loading ? null : saveProfile,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.green.shade600,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Save Profile",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  //                   MODERN TEXTFIELD BUILDER
  // -------------------------------------------------------------
  Widget buildTextField({
    required String label,
    required IconData icon,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade700),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      keyboardType: keyboard,
      onChanged: onChanged,
      validator: validator,
    );
  }
}