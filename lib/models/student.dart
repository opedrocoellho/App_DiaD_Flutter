class Student {
  final int? id;
  final String nome;
  final String turma;
  final String matricula;

  Student({this.id, required this.nome, required this.turma, required this.matricula});

  factory Student.fromMap(Map<String, dynamic> m) => Student(
    id: m['id'] as int?,
    nome: m['nome'] as String,
    turma: m['turma'] as String,
    matricula: m['matricula'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'nome': nome,
    'turma': turma,
    'matricula': matricula,
  };
}
