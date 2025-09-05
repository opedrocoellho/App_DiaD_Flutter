class Talk {
  final int? id;
  final String titulo;
  final String palestrante;
  final int vagas;

  Talk({this.id, required this.titulo, required this.palestrante, required this.vagas});

  factory Talk.fromMap(Map<String, dynamic> m) => Talk(
    id: m['id'] as int?,
    titulo: m['titulo'] as String,
    palestrante: m['palestrante'] as String,
    vagas: m['vagas'] as int,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'titulo': titulo,
    'palestrante': palestrante,
    'vagas': vagas,
  };
}
