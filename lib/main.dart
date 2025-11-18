import 'dart:convert'; // Para poder leer el JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // El paquete para conectar a internet

// --- AÑADIDOS PARA FIREBASE ---
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
// --- FIN DE AÑADIDOS ---


// --- main() MODIFICADA PARA FIREBASE ---
void main() async { // 1. Se vuelve 'async'
  
  // 2. Se añaden estas líneas ANTES del runApp
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Esta era tu línea original
  runApp(const MyApp());
}
// --- FIN DE LA MODIFICACIÓN ---

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokeAPI Demo',
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
      ),
      home: const PokemonScreen(),
    );
  }
}

// --- 1. EL MODELO (El molde para los datos) ---
class Pokemon {
  final String name;
  final String imageUrl;

  const Pokemon({required this.name, required this.imageUrl});

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      name: json['name'],
      // La imagen está escondida dentro de 'sprites' -> 'front_default'
      imageUrl: json['sprites']['front_default'],
    );
  }
}

// --- 2. LA PANTALLA PRINCIPAL ---
class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  late Future<Pokemon> futurePokemon;

  @override
  void initState() {
    super.initState();
    // Aquí le decimos qué Pokémon buscar al iniciar
    futurePokemon = fetchPokemon('charizard');
  }

  // Función para ir a internet
  Future<Pokemon> fetchPokemon(String name) async {
    final response = await http.get(
      Uri.parse('https://pokeapi.co/api/v2/pokemon/$name'),
    );

    if (response.statusCode == 200) {
      // Si la respuesta es OK, convertimos los datos
      return Pokemon.fromJson(jsonDecode(response.body));
    } else {
      // Si falla, lanzamos error
      throw Exception('Fallo al cargar el Pokémon');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Primera Petición HTTP'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: FutureBuilder<Pokemon>(
          future: futurePokemon,
          builder: (context, snapshot) {
            // CASO 1: Tenemos datos
            if (snapshot.hasData) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    snapshot.data!.imageUrl,
                    scale: 0.5, // Hace la imagen más grande
                    width: 250,
                    fit: BoxFit.cover,
                  ),
                  Text(
                    snapshot.data!.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              );
            }
            // CASO 2: Hubo un error
            else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }

            // CASO 3: Cargando... (Círculo girando)
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}