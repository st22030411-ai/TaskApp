import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_task_screen.dart';
import '../services/firebase_service.dart';
import '../services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  double? temperature;
  String? city;
  String? icon;

  final WeatherService weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadWeather() async {
    try {
      var weather = await weatherService.getWeather();

      setState(() {
        temperature = weather["temp"];
        city = weather["city"];
        icon = weather["icon"];
      });
    } catch (e) {
      print("Error cargando clima: $e");
    }
  }

  Stream<QuerySnapshot> getTasks() {
    return FirebaseFirestore.instance.collection("tasks").snapshots();
  }

  void addNewTask() {
    if (titleController.text.isEmpty) return;

    addTask(titleController.text, descriptionController.text);

    titleController.clear();
    descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tareas"), centerTitle: true),

      body: Column(
        children: [
          /// TARJETA CLIMA
          Card(
            margin: const EdgeInsets.all(15),

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: temperature == null
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        /// ICONO CLIMA
                        if (icon != null)
                          Image.network(
                            "https://openweathermap.org/img/wn/$icon@2x.png",
                            width: 60,
                          ),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              city ?? "",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              "${temperature!.toStringAsFixed(1)} °C",
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),

          /// TITULO
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),

            child: TextField(
              controller: titleController,
              decoration: const InputDecoration(
                hintText: "Título de la tarea",
                border: OutlineInputBorder(),
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// DESCRIPCION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),

            child: TextField(
              controller: descriptionController,

              decoration: InputDecoration(
                hintText: "Descripción",
                border: const OutlineInputBorder(),

                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: addNewTask,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// LISTA DE TAREAS
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: getTasks(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No hay tareas todavía"));
                }

                var tasks = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: tasks.length,

                  itemBuilder: (context, index) {
                    var task = tasks[index];

                    return TaskCard(
                      title: task["title"],
                      description: task["description"],
                      date: (task["date"] as Timestamp).toDate(),

                      onEdit: () {
                        titleController.text = task["title"];
                        descriptionController.text = task["description"];

                        showDialog(
                          context: context,

                          builder: (context) {
                            return AlertDialog(
                              title: const Text("Editar tarea"),

                              content: Column(
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  TextField(
                                    controller: titleController,
                                    decoration: const InputDecoration(
                                      labelText: "Título",
                                    ),
                                  ),

                                  TextField(
                                    controller: descriptionController,
                                    decoration: const InputDecoration(
                                      labelText: "Descripción",
                                    ),
                                  ),
                                ],
                              ),

                              actions: [
                                TextButton(
                                  child: const Text("Cancelar"),

                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ),

                                ElevatedButton(
                                  child: const Text("Guardar"),

                                  onPressed: () {
                                    updateTask(
                                      task.id,
                                      titleController.text,
                                      descriptionController.text,
                                    );

                                    Navigator.pop(context);
                                  },
                                ),

                                ElevatedButton(
                                  child: const Text("Eliminar"),

                                  onPressed: () {
                                    showDialog(
                                      context: context,

                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text("Eliminar tarea"),

                                          content: const Text(
                                            "¿Seguro que quieres eliminarla?",
                                          ),

                                          actions: [
                                            TextButton(
                                              child: const Text("Cancelar"),

                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                            ),

                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                      255,
                                                      126,
                                                      126,
                                                      126,
                                                    ),
                                              ),

                                              child: const Text("Eliminar"),

                                              onPressed: () {
                                                deleteTask(task.id);

                                                Navigator.pop(context);
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
