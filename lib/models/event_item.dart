class EventItem {
  final int? id;
  final String dateKey; // 'yyyy-MM-dd'
  String title;
  String note;
  final int createdAt;
  int updatedAt;

  EventItem({
    this.id,
    required this.dateKey,
    required this.title,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventItem.fromMap(Map<String, dynamic> m) => EventItem(
    id: m['id'] as int?,
    dateKey: m['date_key'] as String,
    title: m['title'] as String,
    note: m['note'] as String,
    createdAt: m['created_at'] as int,
    updatedAt: m['updated_at'] as int,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_key': dateKey,
    'title': title,
    'note': note,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
