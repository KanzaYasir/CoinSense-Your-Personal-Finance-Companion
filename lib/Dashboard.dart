import 'package:coin_sense/categories_screen.dart';
import 'package:coin_sense/addIncomeScreen.dart';
import 'package:coin_sense/expense_screen.dart';
import 'package:coin_sense/models/Expense_model.dart';
import 'package:coin_sense/models/Income_model.dart';
import 'package:coin_sense/models/transactionItem_model.dart';
import 'package:coin_sense/settings_screen.dart';
import 'package:coin_sense/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  double totalIncome = 0.0;
  double totalExpense = 0.0;
  List<IncomeModel> incomes = [];
  List<ExpenseModel> expenses = [];
  String selectedCurrency = 'PKR';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchCurrency();
    fetchIncome();
    fetchExpenses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> fetchCurrency() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          selectedCurrency = doc.data()?['selectedCurrency'] ?? 'PKR';
        });
      }
    } catch (_) {
      // You may want to show a snackbar/log here.
    }
  }

  Future<void> fetchIncome() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('incomes')
          .get();

      double sum = 0.0;
      final fetchedIncomes = <IncomeModel>[];
      for (var d in snapshot.docs) {
        final income = IncomeModel.fromJson(d.data(), d.id);
        sum += income.amount;
        fetchedIncomes.add(income);
      }

      if (mounted) {
        setState(() {
          totalIncome = sum;
          incomes = fetchedIncomes;
        });
      }
    } catch (_) {
      // Optional: show error
    }
  }

  Future<void> fetchExpenses() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('expenses')
          .get();

      double sum = 0.0;
      final fetchedExpenses = <ExpenseModel>[];
      for (var d in snapshot.docs) {
        final expense = ExpenseModel.fromJson(d.data(), d.id);
        sum += expense.amount;
        fetchedExpenses.add(expense);
      }

      if (mounted) {
        setState(() {
          totalExpense = sum;
          expenses = fetchedExpenses;
        });
      }
    } catch (_) {
      // Optional: show error
    }
  }

  List<TransactionItem> getAllTransactions() {
    final allTransactions = <TransactionItem>[
      ...incomes.map(
        (inc) => TransactionItem(
          id: inc.id,
          category: inc.category,
          amount: inc.amount,
          dateTime: inc.dateTime,
          isIncome: true,
          notes: inc.notes,
        ),
      ),
      ...expenses.map(
        (exp) => TransactionItem(
          id: exp.id,
          category: exp.category,
          amount: exp.amount,
          dateTime: exp.dateTime,
          isIncome: false,
          notes: exp.notes,
        ),
      ),
    ];
    allTransactions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return allTransactions;
  }

  List<TransactionItem> getRecentTransactions() {
    return getAllTransactions().take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Column(
          children: [
            // Top Tab Bar
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.deepOrange,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: "Dashboard"),
                  Tab(text: "Categories"),
                  Tab(text: "Settings"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _dashboardContent(),
                  const CategoriesScreen(),
                  const SettingsScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String title, String value, Color color,
      {bool fullWidth = false}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.black26,
      child: Container(
        width: fullWidth ? double.infinity : 160,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(value,
                style: TextStyle(
                    fontSize: 18, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _dashboardContent() {
    final recentTransactions = getRecentTransactions();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Hello, ${widget.username}",
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // Total Balance with Gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.blueAccent, Colors.cyan],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Balance",
                    style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 10),
                Text(
                  "$selectedCurrency ${(totalIncome - totalExpense).toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Income & Expense Cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _summaryCard("Income",
                    "$selectedCurrency ${totalIncome.toStringAsFixed(2)}", Colors.green),
                const SizedBox(width: 12),
                _summaryCard("Expenses",
                    "$selectedCurrency ${totalExpense.toStringAsFixed(2)}", Colors.red),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent Transactions
          const Text("Recent Transactions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          if (recentTransactions.isEmpty)
            const Text("No recent transactions."),
          ...recentTransactions.map(_transactionTile),

          if (recentTransactions.isNotEmpty)
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryScreen(
                        transactions: getAllTransactions(),
                        selectedCurrency: selectedCurrency,
                      ),
                    ),
                  );
                },
                child: const Text("See All"),
              ),
            ),
        ],
      ),
    );
  }

  Widget _transactionTile(TransactionItem tx) {
    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart, // swipe LEFT to delete
      // If you want swipe RIGHT instead, use startToEnd and move the UI to `background`.
          background: Container(), 
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) => _confirmDeleteDialog(),
      onDismissed: (direction) => _deleteTransactionWithUndo(tx),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: tx.isIncome ? Colors.green[100] : Colors.red[100],
            child: Icon(
              tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: tx.isIncome ? Colors.green : Colors.red,
            ),
          ),
          title: Text(tx.category),
          subtitle: tx.notes != null ? Text(tx.notes!) : null,
          trailing: Text(
            "$selectedCurrency ${tx.amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: tx.isIncome ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDeleteDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTransactionWithUndo(TransactionItem tx) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You are not signed in.')),
      );
      return;
    }

    final coll = tx.isIncome ? 'incomes' : 'expenses';
    // Keep the original data so we can restore on Undo
    final Map<String, dynamic> data = {
      'category': tx.category,
      'amount': tx.amount,
      'dateTime': tx.dateTime,
      'notes': tx.notes,
    };

    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection(coll)
          .doc(tx.id)
          .delete();

      // Update local state immediately for snappy UI
      setState(() {
        if (tx.isIncome) {
          incomes.removeWhere((i) => i.id == tx.id);
          totalIncome = incomes.fold(0.0, (s, i) => s + i.amount);
        } else {
          expenses.removeWhere((e) => e.id == tx.id);
          totalExpense = expenses.fold(0.0, (s, e) => s + e.amount);
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await _db
                    .collection('users')
                    .doc(uid)
                    .collection(coll)
                    .doc(tx.id)
                    .set(data);
                await fetchIncome();
                await fetchExpenses();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to restore: $e')),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete: $e')),
      );
    }
  }

  void _showAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.add_card, color: Colors.green),
                title: const Text("Add Income"),
                onTap: () async {
                  Navigator.pop(context);
                  final added = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
                  );
                  if (added == true) {
                    await fetchIncome();
                    await fetchExpenses();
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.add_business, color: Colors.red),
                title: const Text("Add Expense"),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                  );
                  await fetchExpenses();
                  await fetchIncome();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
