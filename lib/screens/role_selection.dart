import 'package:flutter/material.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      // 🌟 Elegant AppBar
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Choose Your Role",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            // 🌟 Header
            const Text(
              "Who are you?",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),
            const Text(
              "Select a role to continue",
              style: TextStyle(
                  fontSize: 16, color: Colors.black54, letterSpacing: 0.5),
            ),

            const SizedBox(height: 50),

            // 🌟 CUSTOMER CARD (Premium UI)
            _roleCard(
              context: context,
              title: "I am a Customer",
              icon: Icons.person,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(role: "customer"),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            // 🌟 PROVIDER CARD (Premium UI)
            _roleCard(
              context: context,
              title: "I am a Service Provider",
              icon: Icons.engineering,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(role: "provider"),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ********************************************************************************
  // 🌟 REUSABLE PREMIUM CARD WIDGET
  // ********************************************************************************
  Widget _roleCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.4), width: 1.2),
        ),

        child: Row(
          children: [
            // ⭐ Gradient Icon Badge
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.8),
                    color,
                  ],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),

            const SizedBox(width: 20),

            // ⭐ Title
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),

            const Icon(Icons.arrow_forward_ios, color: Colors.black45, size: 20),
          ],
        ),
      ),
    );
  }
}