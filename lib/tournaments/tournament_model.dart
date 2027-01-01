
import 'package:cloud_firestore/cloud_firestore.dart';

class TournamentModel {
  final String id;
  final String name;
  final DateTime? createdAt;

  const TournamentModel({
    required this.id,
    required this.name,
    this.createdAt,
  });

  factory TournamentModel.fromMap(
    Map<String, dynamic> data,
  ) {
    final rawDate = data['createdAt'];
    DateTime? date;

    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is DateTime) {
      date = rawDate;
    }

    return TournamentModel(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? 'Untitled Tournament',
      createdAt: date,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt,
    };
  }
}
