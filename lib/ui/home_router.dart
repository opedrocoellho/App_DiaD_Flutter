import 'package:flutter/material.dart';
import 'student_form_page.dart';
import 'talks_admin_page.dart';
import 'select_talks_page.dart';

class HomeRouter extends StatelessWidget {
  const HomeRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cotemig - Dia D')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Bem-vindo!'),
              const SizedBox(height: 12),
              const Text('Cadastre o estudante, crie palestras e selecione (máx. 2).', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.person),
                label: const Text('Cadastro do Estudante'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentFormPage())),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.event),
                label: const Text('Selecionar Palestras'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SelectTalksPage())),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text('Admin: CRUD de Palestras'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TalksAdminPage())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
