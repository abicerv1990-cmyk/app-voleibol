import 'package:flutter/material.dart';
import 'datos.dart';
import 'marcador_page.dart';
import 'jugadores_page.dart';
import 'estadisticas_page.dart';
import 'entrenamiento_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await datos.cargar();
  runApp(const VoleibolApp());
}

class VoleibolApp extends StatelessWidget {
  const VoleibolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoleyStats',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int indice = 0;

  // Un color por sección: Marcador, Jugadores, Estadísticas, Entrenamiento
  final List<MaterialColor> colores = const [
    Colors.orange,
    Colors.blue,
    Colors.green,
    Colors.purple,
  ];

  final List<Widget> paginas = const [
    MarcadorPage(),
    JugadoresPage(),
    EstadisticasPage(),
    EntrenamientoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final colorBarra = colores[indice].shade700;

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: colores[indice]),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        // Diseño de la barra de arriba (se aplica a las 4 pantallas)
        appBarTheme: AppBarTheme(
          backgroundColor: colorBarra,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        // Colores de las pestañas de Estadísticas sobre la barra de color
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      child: Scaffold(
        body: IndexedStack(index: indice, children: paginas),
        bottomNavigationBar: NavigationBar(
          selectedIndex: indice,
          onDestinationSelected: (i) => setState(() => indice = i),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.scoreboard, color: colores[0]),
              label: 'Marcador',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups, color: colores[1]),
              label: 'Jugadores',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart, color: colores[2]),
              label: 'Estadísticas',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center, color: colores[3]),
              label: 'Entrenamiento',
            ),
          ],
        ),
      ),
    );
  }
}