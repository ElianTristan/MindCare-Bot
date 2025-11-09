class Gad7Item {
  final String id;
  final String text;
  const Gad7Item(this.id, this.text);
}

const gad7Items = <Gad7Item>[
  Gad7Item('q1', 'Sentirte nervioso/a, ansioso/a o al límite'),
  Gad7Item('q2', 'No poder parar o controlar la preocupación'),
  Gad7Item('q3', 'Preocuparte demasiado por diferentes cosas'),
  Gad7Item('q4', 'Dificultad para relajarte'),
  Gad7Item('q5', 'Estar tan inquieto/a que te cuesta estar quieto/a'),
  Gad7Item('q6', 'Enojarte o irritarte con facilidad'),
  Gad7Item('q7', 'Sentir miedo como si algo terrible fuera a pasar'),
];

const gad7Options = <String, int>{
  'Nada en absoluto': 0,
  'Varios días': 1,
  'Más de la mitad de los días': 2,
  'Casi todos los días': 3,
};

String gad7Severity(int total) {
  if (total <= 4) return 'Mínima';
  if (total <= 9) return 'Leve';
  if (total <= 14) return 'Moderada';
  return 'Grave'; // 15-21
}
