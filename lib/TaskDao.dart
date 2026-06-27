import 'package:sqflite/sqflite.dart';

import 'ConnectionDb.dart';
import 'Task.dart';

class TaskDao {
  final db = ConnectionDb.instance;

  // Criar tarefa
  Future<int> insert(Task task) async {
    final database = await db.database;
    return await database.insert('tasks', task.toJson());
  }

  // Listar todas as tarefas
  Future<List<Task>> getAll() async {
    final database = await db.database;

    final result = await database.query(
      'tasks',
      orderBy: 'id DESC',
    );

    return result.map((e) => Task.fromJson(e)).toList();
  }

  // Buscar por ID
  Future<Task?> getById(int id) async {
    final database = await db.database;

    final result = await database.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Task.fromJson(result.first);
    }

    return null;
  }

  // Atualizar
  Future<int> update(Task task) async {
    final database = await db.database;

    return await database.update(
      'tasks',
      task.toJson(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Deletar
  Future<int> delete(int id) async {
    final database = await db.database;

    return await database.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}