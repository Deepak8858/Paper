import 'dart:convert';

class ScannedDocument {
  final String id;
  final String name;
  final String filePath;
  final String thumbnailPath;
  final DateTime dateTime;

  ScannedDocument({
    required this.id,
    required this.name,
    required this.filePath,
    required this.thumbnailPath,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'filePath': filePath,
      'thumbnailPath': thumbnailPath,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  factory ScannedDocument.fromMap(Map<String, dynamic> map) {
    return ScannedDocument(
      id: map['id'],
      name: map['name'],
      filePath: map['filePath'],
      thumbnailPath: map['thumbnailPath'],
      dateTime: DateTime.parse(map['dateTime']),
    );
  }

  String toJson() => json.encode(toMap());

  factory ScannedDocument.fromJson(String source) =>
      ScannedDocument.fromMap(json.decode(source));
}
