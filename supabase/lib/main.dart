import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_pagina.dart';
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
      home: const SplashRedirect(),
    );
  }
}

// Verifica se o usuário já está logado e redireciona para a tela correta
class SplashRedirect extends StatefulWidget {
  const SplashRedirect({super.key});

  @override
  State<SplashRedirect> createState() => _SplashRedirectState();
}

class _SplashRedirectState extends State<SplashRedirect> {
  @override
  void initState() {
    super.initState();
    _redirecionar();
  }

  Future<void> _redirecionar() async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    final sessao = Supabase.instance.client.auth.currentSession;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            sessao != null ? const InventarioPagina() : const AuthPagina(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_rounded, size: 72, color: Colors.indigo),
            SizedBox(height: 16),
            CircularProgressIndicator(color: Colors.indigo),
          ],
        ),
      ),
    );
  }
}