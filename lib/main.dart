import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Livro de Recados',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: RecadosScreen(),
    );
  }
}

class RecadosScreen extends StatefulWidget {
  const RecadosScreen({super.key});
  @override
  State<RecadosScreen> createState() => _RecadosScreenState();
}

class _RecadosScreenState extends State<RecadosScreen> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _mensagemController = TextEditingController();
  List<dynamic> _recados = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarRecados();
  }

  Future<void> _carregarRecados() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.get(
        Uri.parse('http://172.31.64.1:5000/recados'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _recados = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception('Falha ao carregar recados');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  Future<void> _adicionarRecado() async {
    final nome = _nomeController.text;
    final mensagem = _mensagemController.text;

    if (nome.isEmpty || mensagem.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Preencha nome e mensagem!')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://172.31.64.1:5000/recados'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nome': nome, 'mensagem': mensagem}),
      );

      if (response.statusCode == 201) {
        _nomeController.clear();
        _mensagemController.clear();
        _carregarRecados();
      } else {
        throw Exception('Falha ao adicionar recado');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Livro de Recados'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _carregarRecados),
        ],
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nomeController,
                          decoration: InputDecoration(
                            labelText: 'Nome',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _mensagemController,
                          decoration: InputDecoration(
                            labelText: 'Recado',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _adicionarRecado,
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 50),
                          ),
                          child: Text('Enviar Recado'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _recados.length,
                      itemBuilder: (context, index) {
                        final recado = _recados[index];
                        return Card(
                          margin: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: ListTile(
                            title: Text(recado['nome']),
                            subtitle: Text(recado['mensagem']),
                            trailing: Text(
                              recado['data'] != null
                                  ? recado['data'].split(
                                    'T',
                                  )[0] // Formata a data
                                  : '',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
    );
  }
}
