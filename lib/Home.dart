import 'package:flutter/material.dart';

import 'Task.dart';
import 'TaskDao.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TaskDao dao = TaskDao();
  final TextEditingController controller = TextEditingController();

  List<Task> tarefas = [];

  @override
  void initState() {
    super.initState();
    carregarTarefas();
  }

  Future<void> carregarTarefas() async {
    tarefas = await dao.getAll();
    setState(() {});
  }

  Future<void> adicionar() async {
    if (controller.text.isEmpty) return;

    await dao.insert(
      Task(
        task: controller.text,
        done: false,
        created: DateTime.now().toString(),
      ),
    );

    controller.clear();
    carregarTarefas();
  }

  Future<void> concluir(Task task) async {
    task.done = !task.done;
    await dao.update(task);
    carregarTarefas();
  }

  Future<void> excluir(int id) async {
    await dao.delete(id);
    carregarTarefas();
  }

  Future<void> editar(Task task) async {
    // Busca a tarefa pelo ID (atende ao requisito do professor)
    Task? tarefa = await dao.getById(task.id!);

    if (tarefa == null) return;

    controller.text = tarefa.task;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Editar tarefa"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: "Tarefa",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.clear();
                Navigator.pop(context);
              },
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () async {
                tarefa.task = controller.text;

                await dao.update(tarefa);

                controller.clear();

                Navigator.pop(context);

                carregarTarefas();
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Tarefas"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: "Nova tarefa",
                    ),
                  ),
                ),
                IconButton(
                  onPressed: adicionar,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: tarefas.length,
                itemBuilder: (context, index) {
                  final tarefa = tarefas[index];

                  return Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: tarefa.done,
                        onChanged: (_) => concluir(tarefa),
                      ),
                      title: Text(
                        tarefa.task,
                        style: TextStyle(
                          decoration: tarefa.done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      subtitle: Text(tarefa.created),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            onPressed: () => editar(tarefa),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () => excluir(tarefa.id!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}