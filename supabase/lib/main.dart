// DAVI DE ASSIS FABRICIO 
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'inventario_pagina.dart';

 void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kqalfyvsmwtyhwfdgzyx.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtxYWxmeXZzbXd0eWh3ZmRnenl4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg0NzAzMzMsImV4cCI6MjA5NDA0NjMzM30.E1ZlF1e5mvXSxUt56oD0u5NaCkCm56gygpqqXPOBT_k',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventário',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const InventarioPagina(),
    );
  }
}
