class Phq9Item {
  final String id;
  final String text;
  const Phq9Item(this.id, this.text);
}

const phq9Items = <Phq9Item>[
  Phq9Item('q1', 'Poco interés o placer en hacer cosas'),
  Phq9Item('q2', 'Te has sentido decaído/a, deprimido/a o sin esperanzas'),
  Phq9Item('q3',
      'Dificultad para quedarte o permanecer dormido/a, o dormir demasiado'),
  Phq9Item('q4', 'Te has sentido cansado/a o con poca energía'),
  Phq9Item('q5', 'Poco apetito o comer en exceso'),
  Phq9Item('q6',
      'Te has sentido mal contigo mismo/a — o que eres un fracaso o has quedado mal contigo o con tu familia'),
  Phq9Item('q7',
      'Dificultad para concentrarte en cosas, como leer el periódico o ver la televisión'),
  Phq9Item('q8',
      'Te has movido o hablado tan lentamente que otras personas podrían haberlo notado, o lo contrario — tan inquieto/a o agitado/a que te has estado moviendo mucho más de lo usual'),
  Phq9Item('q9',
      'Pensamientos de que estarías mejor muerto/a o de hacerte daño de alguna manera'),
];

const phq9Options = <String, int>{
  'Nada en absoluto': 0,
  'Varios días': 1,
  'Más de la mitad de los días': 2,
  'Casi todos los días': 3,
};

String phq9Severity(int total) {
  if (total <= 4) return 'Mínima';
  if (total <= 9) return 'Leve';
  if (total <= 14) return 'Moderada';
  if (total <= 19) return 'Moderadamente grave';
  return 'Grave';
}
