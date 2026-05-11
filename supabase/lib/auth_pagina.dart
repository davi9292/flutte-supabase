import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'inventario_pagina.dart';

class AuthPagina extends StatefulWidget {
  const AuthPagina({super.key});

  @override
  State<AuthPagina> createState() => _AuthPaginaState();
}

class _AuthPaginaState extends State<AuthPagina>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  // Controla se mostra Login ou Cadastro
  late TabController _tabController;

  // Controllers Login
  final _loginEmailController = TextEditingController();
  final _loginSenhaController = TextEditingController();

  // Controllers Cadastro
  final _cadastroEmailController = TextEditingController();
  final _cadastroSenhaController = TextEditingController();
  final _cadastroConfirmarSenhaController = TextEditingController();

  bool _loginSenhaVisivel = false;
  bool _cadastroSenhaVisivel = false;
  bool _cadastroConfirmarVisivel = false;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginSenhaController.dispose();
    _cadastroEmailController.dispose();
    _cadastroSenhaController.dispose();
    _cadastroConfirmarSenhaController.dispose();
    super.dispose();
  }

  // LOGIN com email e senha
  Future<void> _fazerLogin() async {
    final email = _loginEmailController.text.trim();
    final senha = _loginSenhaController.text.trim();

    if (email.isEmpty || senha.isEmpty) {
      _mostrarSnackBar('Preencha todos os campos!', Colors.orange);
      return;
    }

    setState(() => _carregando = true);

    try {
      await supabase.auth.signInWithPassword(email: email, password: senha);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const InventarioPagina()),
        );
      }
    } on AuthException catch (e) {
      _mostrarSnackBar(_traduzirErro(e.message), Colors.red);
    } catch (e) {
      _mostrarSnackBar('Erro inesperado: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // CADASTRO com email e senha
  Future<void> _fazerCadastro() async {
    final email = _cadastroEmailController.text.trim();
    final senha = _cadastroSenhaController.text.trim();
    final confirmar = _cadastroConfirmarSenhaController.text.trim();

    if (email.isEmpty || senha.isEmpty || confirmar.isEmpty) {
      _mostrarSnackBar('Preencha todos os campos!', Colors.orange);
      return;
    }

    if (senha != confirmar) {
      _mostrarSnackBar('As senhas não coincidem!', Colors.red);
      return;
    }

    if (senha.length < 6) {
      _mostrarSnackBar('A senha deve ter pelo menos 6 caracteres!', Colors.red);
      return;
    }

    setState(() => _carregando = true);

    try {
      final resposta =
          await supabase.auth.signUp(email: email, password: senha);

      if (resposta.user != null) {
        if (mounted) {
          // Tenta logar automaticamente após cadastro
          await supabase.auth
              .signInWithPassword(email: email, password: senha);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const InventarioPagina()),
          );
        }
      } else {
        _mostrarSnackBar(
            'Verifique seu e-mail para confirmar o cadastro.', Colors.blue);
      }
    } on AuthException catch (e) {
      _mostrarSnackBar(_traduzirErro(e.message), Colors.red);
    } catch (e) {
      _mostrarSnackBar('Erro inesperado: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // Traduz mensagens de erro do Supabase para português
  String _traduzirErro(String mensagem) {
    if (mensagem.contains('Invalid login credentials')) {
      return 'E-mail ou senha incorretos.';
    } else if (mensagem.contains('Email not confirmed')) {
      return 'Confirme seu e-mail antes de entrar.';
    } else if (mensagem.contains('User already registered')) {
      return 'Este e-mail já está cadastrado.';
    } else if (mensagem.contains('Password should be at least')) {
      return 'A senha deve ter pelo menos 6 caracteres.';
    } else if (mensagem.contains('Unable to validate email address')) {
      return 'E-mail inválido.';
    }
    return mensagem;
  }

  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Logo / Título ──────────────────────────────────
                const Icon(Icons.inventory_2_rounded,
                    size: 72, color: Colors.indigo),
                const SizedBox(height: 12),
                const Text(
                  'Inventário',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const Text(
                  'Gerencie seus produtos',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),

                // ── Card com abas Login / Cadastro ─────────────────
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Abas
                        TabBar(
                          controller: _tabController,
                          labelColor: Colors.indigo,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Colors.indigo,
                          tabs: const [
                            Tab(text: 'Entrar'),
                            Tab(text: 'Criar Conta'),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Conteúdo das abas
                        SizedBox(
                          height: 280,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              // ── ABA LOGIN ──────────────────────
                              _buildLoginForm(),

                              // ── ABA CADASTRO ───────────────────
                              _buildCadastroForm(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        TextField(
          controller: _loginEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'E-mail',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _loginSenhaController,
          obscureText: !_loginSenhaVisivel,
          decoration: InputDecoration(
            labelText: 'Senha',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_loginSenhaVisivel
                  ? Icons.visibility_off
                  : Icons.visibility),
              onPressed: () =>
                  setState(() => _loginSenhaVisivel = !_loginSenhaVisivel),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _carregando ? null : _fazerLogin,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: _carregando
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Entrar', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget _buildCadastroForm() {
    return Column(
      children: [
        TextField(
          controller: _cadastroEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'E-mail',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _cadastroSenhaController,
          obscureText: !_cadastroSenhaVisivel,
          decoration: InputDecoration(
            labelText: 'Senha',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_cadastroSenhaVisivel
                  ? Icons.visibility_off
                  : Icons.visibility),
              onPressed: () => setState(
                  () => _cadastroSenhaVisivel = !_cadastroSenhaVisivel),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _cadastroConfirmarSenhaController,
          obscureText: !_cadastroConfirmarVisivel,
          decoration: InputDecoration(
            labelText: 'Confirmar Senha',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_cadastroConfirmarVisivel
                  ? Icons.visibility_off
                  : Icons.visibility),
              onPressed: () => setState(() =>
                  _cadastroConfirmarVisivel = !_cadastroConfirmarVisivel),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _carregando ? null : _fazerCadastro,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: _carregando
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Criar Conta', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }
}