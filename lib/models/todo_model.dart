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

  // 1. Классты телефон түшүнө турган форматка (Map/JSON) айлантуучу функция
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
      'priority': priority,
    };
  }


  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as String,
      title: json['title'] as String,
      isDone: json['isDone'] as bool,
      priority: json['priority'] as String,
    );
  }
}
