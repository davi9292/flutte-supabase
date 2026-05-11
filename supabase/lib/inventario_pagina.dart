// DAVI DE ASSIS FABRICIO
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
 
class InventarioPagina extends StatefulWidget {
  const InventarioPagina({super.key});
 
  @override
  State<InventarioPagina> createState() => _InventarioPaginaState();
}
 
class _InventarioPaginaState extends State<InventarioPagina> {
  final supabase = Supabase.instance.client;
 
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _quantidadeController = TextEditingController();
  final TextEditingController _precoController = TextEditingController();
 
  late Future<List<Map<String, dynamic>>> _produtosFuture;
 
  @override
  void initState() {
    super.initState();
    _carregarProdutos();
  }
 
  // READ
  void _carregarProdutos() {
    setState(() {
      _produtosFuture = supabase
          .from('produtos')
          .select()
          .order('created_at', ascending: false)
          .then((data) => List<Map<String, dynamic>>.from(data));
    });
  }
 
  // CREATE
  Future<void> _salvarProduto() async {
    final nome = _nomeController.text.trim();
    final quantidadeTexto = _quantidadeController.text.trim();
    final precoTexto = _precoController.text.trim();
 
    if (nome.isEmpty || quantidadeTexto.isEmpty || precoTexto.isEmpty) {
      _mostrarSnackBar('Preencha todos os campos!', Colors.orange);
      return;
    }
 
    final quantidade = int.tryParse(quantidadeTexto);
    final preco = double.tryParse(precoTexto.replaceAll(',', '.'));
 
    if (quantidade == null || preco == null) {
      _mostrarSnackBar('Quantidade ou Preço inválido!', Colors.red);
      return;
    }
 
    try {
      await supabase.from('produtos').insert({
        'nome': nome,
        'quantidade': quantidade,
        'preco': preco,
      });
 
      _nomeController.clear();
      _quantidadeController.clear();
      _precoController.clear();
 
      _mostrarSnackBar('Produto salvo com sucesso!', Colors.green);
      _carregarProdutos();
    } catch (e) {
      _mostrarSnackBar('Erro ao salvar: $e', Colors.red);
    }
  }
 
  // UPDATE: incrementa +1 ao tocar no item
  Future<void> _incrementarQuantidade(int id, int quantidadeAtual) async {
    try {
      await supabase
          .from('produtos')
          .update({'quantidade': quantidadeAtual + 1}).eq('id', id);
 
      _mostrarSnackBar('Quantidade atualizada!', Colors.blue);
      _carregarProdutos();
    } catch (e) {
      _mostrarSnackBar('Erro ao atualizar: $e', Colors.red);
    }
  }
 
  // UPDATE: edita nome, quantidade e preço via diálogo
  Future<void> _abrirDialogoEdicao(Map<String, dynamic> produto) async {
    final editNome = TextEditingController(text: produto['nome']);
    final editQtd =
        TextEditingController(text: produto['quantidade'].toString());
    final editPreco = TextEditingController(
        text:
            double.tryParse(produto['preco'].toString())?.toStringAsFixed(2) ??
                '0.00');
 
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Produto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editNome,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: editQtd,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: editPreco,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Preço (R\$)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
 
    if (confirmou != true) return;
 
    final novoNome = editNome.text.trim();
    final novaQtd = int.tryParse(editQtd.text.trim());
    final novoPreco =
        double.tryParse(editPreco.text.trim().replaceAll(',', '.'));
 
    if (novoNome.isEmpty || novaQtd == null || novoPreco == null) {
      _mostrarSnackBar('Dados inválidos!', Colors.orange);
      return;
    }
 
    try {
      await supabase.from('produtos').update({
        'nome': novoNome,
        'quantidade': novaQtd,
        'preco': novoPreco,
      }).eq('id', produto['id']);
 
      _mostrarSnackBar('Produto atualizado!', Colors.indigo);
      _carregarProdutos();
    } catch (e) {
      _mostrarSnackBar('Erro ao editar: $e', Colors.red);
    }
  }
 
  // DELETE
  Future<void> _deletarProduto(int id) async {
    try {
      await supabase.from('produtos').delete().eq('id', id);
      _mostrarSnackBar('Produto removido!', Colors.grey);
      _carregarProdutos();
    } catch (e) {
      _mostrarSnackBar('Erro ao deletar: $e', Colors.red);
    }
  }
 
  Future<void> _confirmarDelecao(int id, String nome) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja remover "$nome" do inventário?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remover', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
 
    if (confirmar == true) await _deletarProduto(id);
  }
 
  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        duration: const Duration(seconds: 2),
      ),
    );
  }
 
  @override
  void dispose() {
    _nomeController.dispose();
    _quantidadeController.dispose();
    _precoController.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventário de Produtos'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ── Formulário de cadastro ──────────────────────────────
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Cadastrar Produto',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.inventory_2),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quantidadeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantidade',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.numbers),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _precoController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Preço (R\$)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _salvarProduto,
                      icon: const Icon(Icons.save),
                      label: const Text('Salvar Produto'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
 
            const SizedBox(height: 16),
 
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Produtos Cadastrados',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
 
            // ── Lista de produtos ───────────────────────────────────
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _produtosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
 
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Erro ao carregar produtos:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }
 
                  final produtos = snapshot.data ?? [];
 
                  if (produtos.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox, size: 60, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'Nenhum produto cadastrado.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }
 
                  return ListView.separated(
                    itemCount: produtos.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final produto = produtos[index];
                      final int id = produto['id'];
                      final String nome = produto['nome'] ?? '';
                      final int quantidade = produto['quantidade'] ?? 0;
                      final double preco =
                          double.tryParse(produto['preco'].toString()) ?? 0.0;
 
                      // BÔNUS: cor do preço
                      final Color corPreco =
                          preco > 100.0 ? Colors.green : Colors.red;
 
                      return ListTile(
                        // Toque simples → incrementa quantidade (+1)
                        onTap: () => _incrementarQuantidade(id, quantidade),
                        // Toque longo → abre diálogo de edição
                        onLongPress: () => _abrirDialogoEdicao(produto),
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: Text(
                            nome.isNotEmpty ? nome[0].toUpperCase() : '?',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ),
                        title: Text(
                          nome,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                            'Qtd: $quantidade  •  Toque longo para editar'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Preço colorido (bônus)
                            Text(
                              'R\$ ${preco.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: corPreco,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Botão editar
                            IconButton(
                              icon:
                                  const Icon(Icons.edit, color: Colors.indigo),
                              tooltip: 'Editar produto',
                              onPressed: () => _abrirDialogoEdicao(produto),
                            ),
                            // Botão deletar
                            IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Remover produto',
                              onPressed: () => _confirmarDelecao(id, nome),
                            ),
                          ],
                        ),
                      );
                    },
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
// PAGINA CERTA