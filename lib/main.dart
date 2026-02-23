import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {

  runApp(const MyApp());

}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return const MaterialApp(

      debugShowCheckedModeBanner: false,

      home: HomeScreen(),

    );

  }

}

class Estudiante {

  int? id;
  String nombre;
  int edad;

  Estudiante({
    this.id,
    required this.nombre,
    required this.edad,
  });

  Map<String, dynamic> toMap() {

    return {

      'id': id,
      'nombre': nombre,
      'edad': edad,

    };

  }

  factory Estudiante.fromMap(Map<String, dynamic> map) {

    return Estudiante(

      id: map['id'],
      nombre: map['nombre'],
      edad: map['edad'],

    );

  }

}


class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {

    if (_database != null) return _database!;

    _database = await _initDB();

    return _database!;

  }

  Future<Database> _initDB() async {

    final dbPath = await getDatabasesPath();

    final path = join(dbPath, 'estudiantes.db');

    return await openDatabase(

      path,

      version: 1,

      onCreate: (db, version) async {

        await db.execute('''

CREATE TABLE estudiantes(
id INTEGER PRIMARY KEY AUTOINCREMENT,
nombre TEXT NOT NULL,
edad INTEGER NOT NULL
)

''');

      },

    );

  }


  Future insert(Estudiante estudiante) async {

    final db = await instance.database;

    await db.insert('estudiantes', estudiante.toMap());

  }


  Future<List<Estudiante>> getAll() async {

    final db = await instance.database;

    final result = await db.query('estudiantes');

    return result.map((e) => Estudiante.fromMap(e)).toList();

  }

  
  Future delete(int id) async {

    final db = await instance.database;

    await db.delete(
      'estudiantes',
      where: 'id=?',
      whereArgs: [id],
    );

  }


  Future update(Estudiante estudiante) async {

    final db = await instance.database;

    await db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'id=?',
      whereArgs: [estudiante.id],
    );

  }

}

class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

}

class _HomeScreenState extends State<HomeScreen> {

  List<Estudiante> lista = [];

  final nombreController = TextEditingController();

  final edadController = TextEditingController();

  Estudiante? estudianteEditar;

  @override
  void initState() {

    super.initState();

    cargar();

  }

  cargar() async {

    lista = await DatabaseHelper.instance.getAll();

    setState(() {});

  }

  guardar() async {

    String nombre = nombreController.text;

    int edad = int.parse(edadController.text);

    if (estudianteEditar == null) {

      await DatabaseHelper.instance.insert(

        Estudiante(
          nombre: nombre,
          edad: edad,
        ),

      );

    } else {

      await DatabaseHelper.instance.update(

        Estudiante(
          id: estudianteEditar!.id,
          nombre: nombre,
          edad: edad,
        ),

      );

      estudianteEditar = null;

    }

    nombreController.clear();

    edadController.clear();

    cargar();

  }

  eliminar(int id) async {

    await DatabaseHelper.instance.delete(id);

    cargar();

  }

  editar(Estudiante e) {

    estudianteEditar = e;

    nombreController.text = e.nombre;

    edadController.text = e.edad.toString();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Gestión de Estudiantes"),
      ),

      body: Padding(

        padding: const EdgeInsets.all(10),

        child: Column(

          children: [

            TextField(

              controller: nombreController,

              decoration: const InputDecoration(
                labelText: "Nombre",
              ),

            ),

            TextField(

              controller: edadController,

              keyboardType: TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Edad",
              ),

            ),

            ElevatedButton(

              onPressed: guardar,

              child: Text(
                estudianteEditar == null
                    ? "Guardar"
                    : "Actualizar",
              ),

            ),

            Expanded(

              child: ListView.builder(

                itemCount: lista.length,

                itemBuilder: (context, index) {

                  final e = lista[index];

                  return ListTile(

                    title: Text(e.nombre),

                    subtitle: Text("Edad: ${e.edad}"),

                    leading: Text(e.id.toString()),

                    trailing: Row(

                      mainAxisSize: MainAxisSize.min,

                      children: [

                        IconButton(

                          icon: const Icon(Icons.edit),

                          onPressed: () => editar(e),

                        ),

                        IconButton(

                          icon: const Icon(Icons.delete),

                          onPressed: () => eliminar(e.id!),

                        ),

                      ],

                    ),

                  );

                },

              ),

            )

          ],

        ),

      ),

    );

  }

}