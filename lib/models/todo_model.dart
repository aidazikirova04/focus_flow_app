class TodoModel {
  final String id;
  final String title;
  final bool isDone;
  final String priority;

  TodoModel({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.priority,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'is_done': isDone,
      'priority': priority,
    };
  }

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'].toString(),
      title: json['title'] as String,
      isDone: json['is_done'] as bool? ?? false,
      priority: json['priority'] as String? ?? 'Medium',
    );
  }
}
