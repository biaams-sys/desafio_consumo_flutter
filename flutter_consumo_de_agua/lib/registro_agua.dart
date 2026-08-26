class RegistroAgua {
  String id;
  String data;
  double quantidadeMl;
  double pesoKg;

  RegistroAgua({
    required this.id,
    required this.data,
    required this.quantidadeMl,
    required this.pesoKg,
  });

  double get metaDiariaMl => pesoKg * 35;

  double get porcentagemMeta => (quantidadeMl / metaDiariaMl) * 100;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data': data,
      'quantidadeMl': quantidadeMl,
      'pesoKg': pesoKg,
    };
  }

  factory RegistroAgua.fromMap(Map<String, dynamic> map) {
    return RegistroAgua(
      id: map['id'],
      data: map['data'],
      quantidadeMl: (map['quantidadeMl'] as num).toDouble(),
      pesoKg: (map['pesoKg'] as num).toDouble(),
    );
  }
}