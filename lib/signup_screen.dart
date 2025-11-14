import 'package:coin_sense/Dashboard.dart';
import 'package:coin_sense/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  
  final List<Map<String, String>> currencies = [
    {'code': 'USD', 'name': 'US Dollar'},
    {'code': 'EUR', 'name': 'Euro'},
    {'code': 'JPY', 'name': 'Japanese Yen'},
    {'code': 'GBP', 'name': 'British Pound Sterling'},
    {'code': 'AUD', 'name': 'Australian Dollar'},
    {'code': 'CAD', 'name': 'Canadian Dollar'},
    {'code': 'CHF', 'name': 'Swiss Franc'},
    {'code': 'CNY', 'name': 'Chinese Yuan Renminbi'},
    {'code': 'HKD', 'name': 'Hong Kong Dollar'},
    {'code': 'NZD', 'name': 'New Zealand Dollar'},
    {'code': 'KRW', 'name': 'South Korean Won'},
    {'code': 'SEK', 'name': 'Swedish Krona'},
    {'code': 'SGD', 'name': 'Singapore Dollar'},
    {'code': 'NOK', 'name': 'Norwegian Krone'},
    {'code': 'MXN', 'name': 'Mexican Peso'},
    {'code': 'INR', 'name': 'Indian Rupee'},
    {'code': 'RUB', 'name': 'Russian Ruble'},
    {'code': 'ZAR', 'name': 'South African Rand'},
    {'code': 'TRY', 'name': 'Turkish Lira'},
    {'code': 'BRL', 'name': 'Brazilian Real'},
    {'code': 'TWD', 'name': 'New Taiwan Dollar'},
    {'code': 'DKK', 'name': 'Danish Krone'},
    {'code': 'PLN', 'name': 'Polish Zloty'},
    {'code': 'THB', 'name': 'Thai Baht'},
    {'code': 'IDR', 'name': 'Indonesian Rupiah'},
    {'code': 'HUF', 'name': 'Hungarian Forint'},
    {'code': 'CZK', 'name': 'Czech Koruna'},
    {'code': 'ILS', 'name': 'Israeli New Shekel'},
    {'code': 'CLP', 'name': 'Chilean Peso'},
    {'code': 'PHP', 'name': 'Philippine Peso'},
    {'code': 'AED', 'name': 'UAE Dirham'},
    {'code': 'COP', 'name': 'Colombian Peso'},
    {'code': 'SAR', 'name': 'Saudi Riyal'},
    {'code': 'MYR', 'name': 'Malaysian Ringgit'},
    {'code': 'RON', 'name': 'Romanian Leu'},
    {'code': 'PKR', 'name': 'Pakistani Rupee'},
    {'code': 'EGP', 'name': 'Egyptian Pound'},
    {'code': 'KWD', 'name': 'Kuwaiti Dinar'},
    {'code': 'QAR', 'name': 'Qatari Riyal'},
    {'code': 'BHD', 'name': 'Bahraini Dinar'},
    {'code': 'OMR', 'name': 'Omani Rial'},
    {'code': 'VND', 'name': 'Vietnamese Dong'},
  ];
  
  String selectedCurrency = 'PKR';
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool validateInputs() {
    if (nameController.text.isEmpty) {
      showSnackbar('Please enter a username');
      return false;
    }
    if (emailController.text.isEmpty ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailController.text)) {
      showSnackbar('Please enter a valid email');
      return false;
    }
    if (passwordController.text.isEmpty || passwordController.text.length < 6) {
      showSnackbar('Password must be at least 6 characters');
      return false;
    }
    if (selectedCurrency.isEmpty) {
      showSnackbar('Please select a currency');
      return false;
    }
    return true;
  }

  Future<void> signUpUser() async {
    if (!validateInputs()) return;

    final username = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() => isLoading = true);

    try {
      final usernameDoc = await FirebaseFirestore.instance
          .collection('usernames')
          .doc(username)
          .get();

      if (usernameDoc.exists) {
        showSnackbar('Username already taken');
        setState(() => isLoading = false);
        return;
      }

      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;
      await userCredential.user!.updateDisplayName(username);
      await userCredential.user!.reload();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'username': username,
        'email': email,
        'selectedCurrency': selectedCurrency,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('usernames')
          .doc(username)
          .set({'uid': uid});

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(username: username),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'email-already-in-use') {
        message = 'Email already in use';
      } else if (e.code == 'weak-password') {
        message = 'Password should be at least 6 characters';
      } else {
        message = e.message ?? 'Signup failed';
      }
      showSnackbar(message);
    } catch (e) {
      showSnackbar('Something went wrong: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF42A5F5), Color(0xFF26C6DA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 20),
                        // Back button to LoginScreen
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new,
                                color: Colors.white),
                            onPressed: () {
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const LoginScreen()));
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Create Account",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Sign up to start tracking your budget",
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(fontSize: 18, color: Colors.white70),
                        ),
                        const SizedBox(height: 40),
                        buildTextField(
                            controller: nameController,
                            label: 'Username',
                            icon: Icons.person),
                        const SizedBox(height: 20),
                        buildTextField(
                            controller: emailController,
                            label: 'Email',
                            icon: Icons.email),
                        const SizedBox(height: 20),
                        buildTextField(
                            controller: passwordController,
                            label: 'Password',
                            icon: Icons.lock,
                            obscureText: true),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          value: selectedCurrency,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            labelText: 'Currency',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: currencies.map((currency) {
                            return DropdownMenuItem<String>(
                              value: currency['code'],
                              child: Text(
                                  '${currency['code']} - ${currency['name']}'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => selectedCurrency = value);
                            }
                          },
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: signUpUser,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: Colors.orangeAccent,
                          ),
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.orangeAccent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
