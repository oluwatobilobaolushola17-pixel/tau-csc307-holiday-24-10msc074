import 'package:flutter/material.dart';
import 'screens/converter_tab.dart';
import 'screens/cgpa_tab.dart';

final darkMode = ValueNotifier<bool>(false);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const brand = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkMode,
      builder: (context, isDark, _) => MaterialApp(
        title: 'Smart Unit & CGPA Calculator',
        debugShowCheckedModeBanner: false,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          colorSchemeSeed: brand,
          scaffoldBackgroundColor: const Color(0xFFEEF0FF),
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: brand,
          brightness: Brightness.dark,
        ),
        home: const DefaultTabController(length: 2, child: HomeScreen()),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MyApp.brand,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.calculate_rounded),
            SizedBox(width: 10),
            Text('Smart Unit & CGPA Calculator', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Light or dark mode',
            icon: Icon(darkMode.value ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => darkMode.value = !darkMode.value,
          ),
        ],
        bottom: const TabBar(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: [
            Tab(icon: Icon(Icons.swap_horiz), text: 'Converter'),
            Tab(icon: Icon(Icons.school), text: 'CGPA'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [ConverterTab(), CgpaTab()],
      ),
    );
  }
}