import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/student.dart';

class StudentFormPage extends StatefulWidget {
  const StudentFormPage({super.key});

  @override
  State<StudentFormPage> createState() => _StudentFormPageState();
}

class _StudentFormPageState extends State<StudentFormPage> {
  final _f = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _turma = TextEditingController();
  final _matricula = TextEditingController();
  int? _id;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    final db = await DB.instance.database;
    final rows = await db.query('students', limit: 1);
    if (rows.isNotEmpty) {
      final s = Student.fromMap(rows.first);
      setState(() {
        _id = s.id;
        _nome.text = s.nome;
        _turma.text = s.turma;
        _matricula.text = s.matricula;
      });
    }
  }

  Future<void> _save() async {
    if (!_f.currentState!.validate()) return;
    final db = await DB.instance.database;
    final s = Student(id: _id, nome: _nome.text.trim(), turma: _turma.text.trim(), matricula: _matricula.text.trim());
    if (_id == null) {
      await db.insert('students', s.toMap());
    } else {
      await db.update('students', s.toMap(), where: 'id=?', whereArgs: [_id]);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cadastro salvo!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro do Estudante')),
      body: Form(
        key: _f,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome, decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome' : null,
            ),
            TextFormField(
              controller: _turma, decoration: const InputDecoration(labelText: 'Turma'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe a turma' : null,
            ),
            TextFormField(
              controller: _matricula, decoration: const InputDecoration(labelText: 'Matrícula'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe a matrícula' : null,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
