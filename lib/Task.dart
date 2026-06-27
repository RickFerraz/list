class Task {
  int? id;
  String task;
  bool done;
  String created;

  Task({
    this.id,
    required this.task,
    required this.done,
    required this.created,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task': task,
      'done': done ? 1 : 0,
      'created': created,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      task: json['task'],
      done: json['done'] == 1,
      created: json['created'],
    );
  }
}