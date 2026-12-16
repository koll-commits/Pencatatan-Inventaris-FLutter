import 'package:flutter/material.dart';

import 'data/repositori_inventaris.dart';
import 'data/repositori_lokal.dart';
import 'data/service_inventaris.dart';
import 'state/inventaris_notifier.dart';
import 'view/home.dart';

void main() {
  runApp(
    const MyApp(
      repositori: RepositoriLokal(ServiceSharedPreferences()),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.repositori});

  final RepositoriInventaris repositori;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final InventarisNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = InventarisNotifier(widget.repositori);
    _notifier.muatData();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manajemen Inventari',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomeView(notifier: _notifier),
    );
  }
}
