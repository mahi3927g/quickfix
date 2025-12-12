import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'provider_home.dart';
import 'customer_home.dart';

class RegisterScreen extends StatefulWidget {
  final String role;

  const RegisterScreen({super.key, required this.role});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  String name = "";
  String phone = "";
  String email = "";
  String password = "";
  bool loading = false;
  String error = "";

  void register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    try {
      await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
        role: widget.role,
      );

      if (!mounted) return;

      if (widget.role == "provider") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ProviderHome()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => CustomerHome()),
        );
      }
    } catch (e) {
      setState(() => error = "Registration failed: $e");
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = widget.role == "customer";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "${widget.role} Registration",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // ⭐ Gradient Header Avatar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isCustomer
                      ? [Colors.blue.shade400, Colors.blue.shade700]
                      : [Colors.orange.shade400, Colors.orange.shade700],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.transparent,
                child: Icon(
                  isCustomer ? Icons.person : Icons.engineering,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ⭐ Glassmorphic Card
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  )
                ],
              ),

              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // ⭐ Name
                    _buildTextField(
                      label: "Full Name",
                      icon: Icons.person,
                      onChanged: (v) => name = v,
                      validator: (v) =>
                          v!.isEmpty ? "Enter your name" : null,
                    ),

                    const SizedBox(height: 15),

                    // ⭐ Phone
                    _buildTextField(
                      label: "Phone Number",
                      icon: Icons.phone,
                      keyboard: TextInputType.phone,
                      onChanged: (v) => phone = v,
                      validator: (v) =>
                          v!.isEmpty ? "Enter phone number" : null,
                    ),

                    const SizedBox(height: 15),

                    // ⭐ Email
                    _buildTextField(
                      label: "Email Address",
                      icon: Icons.email,
                      onChanged: (v) => email = v,
                      validator: (v) =>
                          v!.contains("@") ? null : "Invalid email",
                    ),

                    const SizedBox(height: 15),

                    // ⭐ Password
                    _buildTextField(
                      label: "Password",
                      icon: Icons.lock,
                      obscure: true,
                      onChanged: (v) => password = v,
                      validator: (v) =>
                          v!.length >= 6 ? null : "Min 6 characters",
                    ),

                    const SizedBox(height: 25),

                    // ⭐ Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: loading ? null : register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isCustomer ? Colors.blue : Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text(
                                "Register",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          error,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------
  // ⭐ Reusable Modern TextField Builder
  // --------------------------------------------------------------
  Widget _buildTextField({
    required String label,
    required IconData icon,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    TextInputType keyboard = TextInputType.text,
    bool obscure = false,
  }) {
    return TextFormField(
      keyboardType: keyboard,
      obscureText: obscure,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade700),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 14,
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
        ),
      ),
    );
  }
}