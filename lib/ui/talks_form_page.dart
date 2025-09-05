import 'package:flutter/material.dart';
import '../models/talk.dart';

class TalksFormPage extends StatefulWidget {
  final Talk? existing;
  const TalksFormPage({super.key, this.existing});

  @override
  State<TalksFormPage> createState() => _TalksFormPageState();
}

class _TalksFormPageState extends State<TalksFormPage> {
  final _f = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _palestrante = TextEditingController();
  final _vagas = TextEditingController(text: '30');

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titulo.text = e.titulo;
      _palestrante.text = e.palestrante;
      _vagas.text = e.vagas.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Nova Palestra' : 'Editar Palestra')),
      body: Form(
        key: _f,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o título' : null,
            ),
            TextFormField(
              controller: _palestrante,
              decoration: const InputDecoration(labelText: 'Palestrante'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o palestrante' : null,
            ),
            TextFormField(
              controller: _vagas,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Vagas'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Número de vagas inválido';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.save),
              label: Text(widget.existing == null ? 'Criar' : 'Salvar'),
              onPressed: () {
                if (!_f.currentState!.validate()) return;
                final talk = Talk(
                  id: widget.existing?.id,
                  titulo: _titulo.text.trim(),
                  palestrante: _palestrante.text.trim(),
                  vagas: int.parse(_vagas.text.trim()),
                );
                Navigator.pop(context, talk);
              },
            )
          ],
        ),
      ),
    );
  }
}
