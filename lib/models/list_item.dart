class ListItem {
  final String id;
  String name;
  bool isDone;
  bool isPending;

  ListItem({
    required this.id,
    required this.name,
    this.isDone = false,
    this.isPending = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isDone': isDone,
        'isPending': isPending,
      };

  factory ListItem.fromJson(Map<String, dynamic> json) => ListItem(
        id: json['id'] as String,
        name: json['name'] as String,
        isDone: json['isDone'] as bool? ?? false,
        isPending: json['isPending'] as bool? ?? false,
      );

  ListItem copyWith({
    String? id,
    String? name,
    bool? isDone,
    bool? isPending,
  }) =>
      ListItem(
        id: id ?? this.id,
        name: name ?? this.name,
        isDone: isDone ?? this.isDone,
        isPending: isPending ?? this.isPending,
      );
}
