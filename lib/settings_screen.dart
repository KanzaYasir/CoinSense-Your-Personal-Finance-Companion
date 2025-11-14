import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coin_sense/signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'main.dart'; // for themeNotifier & flutterLocalNotificationsPlugin

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController budgetController = TextEditingController(text: "1500");

  String selectedTheme = "Light";
  String selectedCurrency = "USD";
  bool notificationsEnabled = true;
  final List<String> periods = ["Daily", "Weekly", "Monthly", "Yearly"];
  String selectedPeriod = "Monthly";
  final List<String> themes = ["Light", "Dark"];
  final List<String> currencies = [
    "USD", "EUR", "GBP", "INR", "JPY", "AUD", "CAD", "CHF", "CNY", "HKD",
    "NZD", "KRW", "SEK", "SGD", "NOK", "MXN", "RUB", "ZAR", "TRY", "BRL",
    "TWD", "DKK", "PLN", "THB", "IDR", "HUF", "CZK", "ILS", "CLP", "PHP",
    "AED", "COP", "SAR", "MYR", "RON", "PKR", "EGP", "KWD", "QAR", "BHD",
    "OMR", "VND",
  ];

  @override
  void initState() {
    super.initState();
    _loadUserSettings();
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      _logout();
    }
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      await flutterLocalNotificationsPlugin.cancelAll();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SignupScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  Future<void> _loadUserSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        selectedTheme = data['theme'] ?? "Light";
        selectedCurrency = data['currency'] ?? "USD";
        selectedPeriod = data['budgetPeriod'] ?? "Monthly";
        budgetController.text = (data['budgetGoal'] ?? 1500).toString();
        notificationsEnabled = data['notificationsEnabled'] ?? true;

        themeNotifier.value = selectedTheme == "Dark" ? ThemeMode.dark : ThemeMode.light;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Budget Section ---
          _buildSectionTitle("Budget Goal"),
          const SizedBox(height: 8),
          _buildDropdown(
            value: selectedPeriod,
            items: periods,
            onChanged: (v) => setState(() => selectedPeriod = v),
          ),
          const SizedBox(height: 8),
          _buildInputCard(
            child: TextField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Enter budget (e.g., 1500)",
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Appearance Section ---
          _buildSectionTitle("Theme"),
          const SizedBox(height: 8),
          _buildDropdown(
            value: selectedTheme,
            items: themes,
            onChanged: (v) {
              setState(() {
                selectedTheme = v;
                themeNotifier.value = selectedTheme == "Dark" ? ThemeMode.dark : ThemeMode.light;
              });
            },
          ),
          const SizedBox(height: 24),

          // --- Currency Section ---
          _buildSectionTitle("Currency"),
          const SizedBox(height: 8),
          _buildDropdown(
            value: selectedCurrency,
            items: currencies,
            onChanged: (v) => setState(() => selectedCurrency = v),
          ),
          const SizedBox(height: 24),

          // --- Notifications Section ---
          _buildSectionTitle("Notifications"),
          SwitchListTile(
            value: notificationsEnabled,
            onChanged: (v) => setState(() => notificationsEnabled = v),
            title: const Text("Enable Notifications",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            activeColor: Colors.deepOrange,
          ),
          const SizedBox(height: 20),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _saveSettings,
              child: const Text("Save Settings",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),

          const SizedBox(height: 40),

          // --- Account Section ---
          _buildSectionTitle("Account"),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout",
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
              onTap: _confirmLogout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) =>
      Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600));

  Widget _buildInputCard({required Widget child}) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: child,
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required Function(String) onChanged}) {
    return _buildInputCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          underline: const SizedBox(),
          onChanged: (v) => onChanged(v!),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        ),
      ),
    );
  }

  Future<void> _saveSettings() async {
    final budget = double.tryParse(budgetController.text) ?? 0;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'budgetGoal': budget,
      'budgetPeriod': selectedPeriod,
      'theme': selectedTheme,
      'currency': selectedCurrency,
      'notificationsEnabled': notificationsEnabled,
    }, SetOptions(merge: true));

    if (notificationsEnabled) {
      await scheduleBudgetNotification(budget, selectedPeriod);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Settings saved successfully")),
    );
  }

  Future<void> scheduleBudgetNotification(double budgetGoal, String period) async {
    final end = DateTime.now(); // You can adjust this to the period's end

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Budget Goal Status',
      'Checking your $period budget goal...',
      tz.TZDateTime.from(end, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_channel',
          'Budget Notifications',
          channelDescription: 'Budget goal notifications',
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
