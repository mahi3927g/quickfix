import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'provider_edit_profile.dart';

class ProviderHome extends StatefulWidget {
  @override
  _ProviderHomeState createState() => _ProviderHomeState();
}

class _ProviderHomeState extends State<ProviderHome> {
  final AuthService _auth = AuthService();

  bool isOnline = false;
  bool loading = true;

  // 🔹 LOAD PROVIDER STATUS (SAFE)
  Future<void> loadStatus() async {
    final uid = _auth.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection("service_providers")
        .doc(uid)
        .get();

    if (!doc.exists) {
      // Create default provider entry if missing
      await FirebaseFirestore.instance
          .collection("service_providers")
          .doc(uid)
          .set({
        "uid": uid,
        "name": "",
        "phone": "",
        "service_type": "",
        "charges": "",
        "latitude": null,
        "longitude": null,
        "isOnline": false,
        "createdAt": FieldValue.serverTimestamp()
      });
      loading = false;
      setState(() {});
      return;
    }

    setState(() {
      isOnline = doc.data()?["isOnline"] ?? false;
      loading = false;
    });
  }

  // 🔹 UPDATE ONLINE STATUS (SAFE)
  Future<void> updateStatus(bool value) async {
    final uid = _auth.currentUser!.uid;

    setState(() => isOnline = value);

    await FirebaseFirestore.instance
        .collection("service_providers")
        .doc(uid)
        .set({"isOnline": value}, SetOptions(merge: true));
  }

  @override
  void initState() {
    super.initState();
    loadStatus();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Provider Home")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      // ---------- APPBAR ----------
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Provider Home",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(role: "provider"),
                ),
              );
            },
          )
        ],
      ),

      // ---------- BODY ----------
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 8),

            // ----- Header Card -----
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade400, Colors.orange.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: Colors.orange.shade100.withOpacity(0.6),
                      blurRadius: 18,
                      offset: const Offset(0, 8))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        )
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: const Icon(Icons.engineering,
                        color: Colors.orange, size: 36),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome Provider",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Toggle your availability so customers can find you.",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 10),

                        // small status chip
                        Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? Colors.green.shade600
                                    : Colors.red.shade400,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  )
                                ],
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                      isOnline
                                          ? Icons.wifi
                                          : Icons.wifi_off,
                                      size: 16,
                                      color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    isOnline ? "ONLINE" : "OFFLINE",
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ----- ONLINE/OFFLINE Toggle Card -----
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: const Offset(0, 6))
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 4),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isOnline ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isOnline ? Icons.wifi : Icons.wifi_off,
                    color: isOnline ? Colors.green : Colors.red,
                    size: 28,
                  ),
                ),
                title: Text(
                  isOnline ? "You are ONLINE" : "You are OFFLINE",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color:
                        isOnline ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
                subtitle: Text(
                  isOnline
                      ? "Customers can see and contact you now."
                      : "You are not visible to customers.",
                  style: const TextStyle(color: Colors.black54),
                ),
                trailing: Transform.scale(
                  scale: 1.15,
                  child: Switch(
                    value: isOnline,
                    activeColor: Colors.green,
                    activeTrackColor: Colors.green.shade100,
                    inactiveThumbColor: Colors.red,
                    inactiveTrackColor: Colors.red.shade100,
                    onChanged: (v) => updateStatus(v),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ----- EDIT PROFILE CTA -----
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProviderEditProfileScreen()),
                ).then((_) => loadStatus()); // refresh after editing
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: const Offset(0, 6))
                  ],
                  border: Border.all(color: Colors.orange.shade100),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.orange.shade100,
                              blurRadius: 8,
                              offset: Offset(0, 6))
                        ],
                      ),
                      child: const Icon(Icons.edit,
                          color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        "Edit Profile",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.black45),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}