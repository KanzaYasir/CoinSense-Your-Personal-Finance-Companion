import 'package:flutter/material.dart';
import 'package:coin_sense/models/transactionItem_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryScreen extends StatefulWidget {
  final List<TransactionItem> transactions;
  final String selectedCurrency;

  const HistoryScreen({
    super.key,
    required this.transactions,
    required this.selectedCurrency,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _auth = FirebaseAuth.instance;
final _db = FirebaseFirestore.instance;

  String _filter = "All"; // All, Income, Expense
  String _searchQuery = "";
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

    // update local state
    setState(() {
      widget.transactions.removeWhere((t) => t.id == tx.id);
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
              setState(() {
                widget.transactions.add(tx);
              });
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

  @override
  Widget build(BuildContext context) {
    // Apply filter
    List<TransactionItem> filtered = widget.transactions.where((tx) {
      if (_filter == "Income" && !tx.isIncome) return false;
      if (_filter == "Expense" && tx.isIncome) return false;
      if (_searchQuery.isNotEmpty &&
          !(tx.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (tx.notes ?? "").toLowerCase().contains(_searchQuery.toLowerCase()))) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title:  Text("All Transactions", style: TextStyle(color: Colors.white),),
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.black87,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "All", child: Text("All")),
              const PopupMenuItem(value: "Income", child: Text("Income")),
              const PopupMenuItem(value: "Expense", child: Text("Expense")),
            ],
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by category or notes",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: filtered.isEmpty
          ? const Center(
              child: Text(
                "No transactions found.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final tx = filtered[index];
                return Dismissible(
                  key: ValueKey(tx.id),
                  direction: DismissDirection.endToStart,
                  background: Container(),
                  secondaryBackground: Container(
                    child: Icon(Icons.delete, color: Colors.white,),
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                    confirmDismiss: (direction) => _confirmDeleteDialog(),
                onDismissed: (direction) => _deleteTransactionWithUndo(tx),

                  child: Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Icon(
                        tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                        color: tx.isIncome ? Colors.green : Colors.red,
                      ),
                      title: Text(tx.category),
                      subtitle: Text(
                        "${tx.notes ?? ""}\n${_formatDate(tx.dateTime)}",
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        "${widget.selectedCurrency} ${tx.amount.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: tx.isIncome ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}
