import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'provider_home.dart';
import 'customer_home.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role; // customer or provider

  const LoginScreen({super.key, required this.role});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  String email = '', password = '';
  bool loading = false;
  String error = '';

  bool _obscurePassword = true; // 👈 new variable for password visibility

  void login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final userCred = await _authService.signInWithEmail(
        email: email.trim(),
        password: password.trim(),
      );

      final role = await _authService.getRole(userCred.user!.uid);

      if (role == "provider") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ProviderHome()),
        );
      } else if (role == "customer") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => CustomerHome()),
        );
      } else {
        setState(() => error = "Role not found in Firestore");
      }
    } catch (e) {
      setState(() => error = "Login failed: $e");
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustomer = widget.role == "customer";
    final Color themeColor = isCustomer ? Colors.blue : Colors.orange;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "${widget.role} Login",
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      themeColor.withOpacity(0.9),
                      themeColor.withOpacity(0.6),
                    ],
                  ),
                ),
                child: Icon(
                  isCustomer ? Icons.person : Icons.engineering,
                  color: Colors.white,
                  size: 48,
                ),
              ),

              const SizedBox(height: 25),

              // LOGIN CARD
              Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),

                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // EMAIL
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email_outlined,
                              color: themeColor),
                        ),
                        onChanged: (v) => email = v,
                        validator: (v) =>
                            v!.contains("@") ? null : "Invalid email",
                      ),

                      const SizedBox(height: 18),

                      // PASSWORD with SHOW/HIDE
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon:
                              Icon(Icons.lock_outline, color: themeColor),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: themeColor,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        obscureText: _obscurePassword,
                        onChanged: (v) => password = v,
                        validator: (v) =>
                            v!.length >= 6 ? null : "Min 6 characters",
                      ),

                      const SizedBox(height: 28),

                      // LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: loading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text(
                                  "Login",
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // REGISTER
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RegisterScreen(role: widget.role),
                            ),
                          );
                        },
                        child: Text(
                          "No account? Register here",
                          style: TextStyle(
                              color: themeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                      ),

                      if (error.isNotEmpty)
                        Text(
                          error,
                          style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}