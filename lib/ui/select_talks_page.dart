import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../models/talk.dart';
import 'student_form_page.dart';

class SelectTalksPage extends StatefulWidget {
  const SelectTalksPage({super.key});

  @override
  State<SelectTalksPage> createState() => _SelectTalksPageState();
}

class _SelectTalksPageState extends State<SelectTalksPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Talk> _talks = [];
  Map<int, int> _remainingByTalk = {}; // talkId -> remaining
  int? _studentId;
  int _myCount = 0;

  Future<void> _load() async {
    final db = await DB.instance.database;

    // student (first/only)
    final sRows = await db.query('students', limit: 1);
    _studentId = sRows.isNotEmpty ? sRows.first['id'] as int : null;

    // talks
    final tRows = await db.query('talks', orderBy: 'id DESC');
    _talks = tRows.map((e) => Talk.fromMap(e)).toList();

    // remaining per talk
    _remainingByTalk.clear();
    for (final t in _talks) {
      final c = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM enrollments WHERE talk_id=?', [t.id])) ?? 0;
      _remainingByTalk[t.id!] = t.vagas - c;
    }

    // my count
    if (_studentId != null) {
      _myCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM enrollments WHERE student_id=?', [_studentId])) ?? 0;
    } else {
      _myCount = 0;
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggle(Talk t) async {
    final db = await DB.instance.database;
    if (_studentId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cadastre o estudante primeiro.')));
      Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentFormPage())).then((_) => _load());
      return;
    }

    // already enrolled?
    final exists = await db.query('enrollments', where: 'student_id=? AND talk_id=?', whereArgs: [_studentId, t.id!], limit: 1);
    if (exists.isNotEmpty) {
      // cancel
      await db.delete('enrollments', where: 'student_id=? AND talk_id=?', whereArgs: [_studentId, t.id!]);
    } else {
      // constraints: max 2 per student + capacity
      final myCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM enrollments WHERE student_id=?', [_studentId])) ?? 0;
      if (myCount >= 2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Você já escolheu 2 palestras.')));
        return;
      }
      final enrolledCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM enrollments WHERE talk_id=?', [t.id!])) ?? 0;
      if (enrolledCount >= t.vagas) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sem vagas nesta palestra.')));
        return;
      }
      await db.insert('enrollments', {'student_id': _studentId, 'talk_id': t.id});
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selecionar Palestras (máx. 2)')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          itemCount: _talks.length,
          itemBuilder: (context, i) {
            final t = _talks[i];
            final rem = _remainingByTalk[t.id] ?? 0;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(t.titulo),
                subtitle: Text('Palestrante: ${t.palestrante}  •  Vagas: $rem/${t.vagas}'),
                trailing: FutureBuilder<List<Map<String, Object?>>>(
                  future: DB.instance.database.then((db) => db.query('enrollments', where: 'student_id=? AND talk_id=?', whereArgs: [_studentId, t.id])),
                  builder: (context, snap) {
                    final isEnrolled = (snap.data ?? []).isNotEmpty;
                    return isEnrolled
                        ? OutlinedButton(onPressed: () => _toggle(t), child: const Text('Cancelar'))
                        : FilledButton(onPressed: rem > 0 ? () => _toggle(t) : null, child: const Text('Escolher'));
                  },
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text('Minhas escolhas: $_myCount / 2'),
        ),
      ),
    );
  }
}
