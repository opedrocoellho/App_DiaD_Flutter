import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/talk.dart';
import 'talks_form_page.dart';

class TalksAdminPage extends StatefulWidget {
  const TalksAdminPage({super.key});

  @override
  State<TalksAdminPage> createState() => _TalksAdminPageState();
}

class _TalksAdminPageState extends State<TalksAdminPage> {
  late Future<List<Talk>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Talk>> _load() async {
    final db = await DB.instance.database;
    final rows = await db.query('talks', orderBy: 'id DESC');
    return rows.map((e) => Talk.fromMap(e)).toList();
  }

  Future<void> _refresh() async => setState(() => _future = _load());

  Future<int> _remaining(int talkId, int capacity) async {
    final db = await DB.instance.database;
    final int used = (Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM enrollments WHERE talk_id=?', [talkId])) ?? 0);
    return capacity - used;
  }

  Future<void> _delete(int id) async {
    final db = await DB.instance.database;
    await db.delete('enrollments', where: 'talk_id=?', whereArgs: [id]);
    await db.delete('talks', where: 'id=?', whereArgs: [id]);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Palestras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final talk = await Navigator.push<Talk?>(context, MaterialPageRoute(builder: (_) => const TalksFormPage()));
              if (talk != null) {
                final db = await DB.instance.database;
                await db.insert('talks', talk.toMap());
                _refresh();
              }
            },
          )
        ],
      ),
      body: FutureBuilder<List<Talk>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return const Center(child: Text('Nenhuma palestra. Toque em + para criar.'));
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final t = list[i];
                return FutureBuilder<int>(
                  future: _remaining(t.id!, t.vagas),
                  builder: (context, remSnap) {
                    final rem = remSnap.data;
                    return ListTile(
                      title: Text(t.titulo),
                      subtitle: Text('Palestrante: ${t.palestrante}  •  Vagas: ${rem ?? "-"} / ${t.vagas}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () async {
                              final edited = await Navigator.push<Talk?>(context, MaterialPageRoute(builder: (_) => TalksFormPage(existing: t)));
                              if (edited != null) {
                                final db = await DB.instance.database;
                                await db.update('talks', edited.toMap(), where: 'id=?', whereArgs: [t.id]);
                                _refresh();
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Excluir palestra'),
                                  content: Text('Deseja excluir "${t.titulo}"?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
                                  ],
                                ),
                              );
                              if (ok == true) await _delete(t.id!);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
