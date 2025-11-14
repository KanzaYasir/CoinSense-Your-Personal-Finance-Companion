import 'package:cloud_firestore/cloud_firestore.dart';

class IncomeModel {
  String id;
  double amount;
  String category;
  DateTime dateTime;
  String? notes;

  IncomeModel({
    this.id = '',
    required this.amount,
    required this.category,
    required this.dateTime,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'category': category,
        'dateTime': Timestamp.fromDate(dateTime),
        'notes': notes,
      };

factory IncomeModel.fromJson(Map<String, dynamic> json, String id) {
  DateTime parsedDate;

  if (json['dateTime'] is Timestamp) {
    parsedDate = (json['dateTime'] as Timestamp).toDate();
  } else if (json['dateTime'] is String) {
    parsedDate = DateTime.tryParse(json['dateTime']) ?? DateTime.now();
  } else {
    parsedDate = DateTime.now();
  }

  return IncomeModel(
    id: id,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] ?? 'No Category',
    dateTime: parsedDate,
    notes: json['notes'],
  );
}

}
