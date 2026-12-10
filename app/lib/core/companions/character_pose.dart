/// Personajes de Ecosaurio.
enum Character {
  eco('Eco'),
  saurio('Saurio');

  const Character(this.displayName);

  /// Nombre que lee el lector de pantalla.
  final String displayName;
}

/// Animaciones de Eco y Saurio, recortadas de las hojas oficiales y de las
/// poses nuevas aprobadas (tool/sprites/extract_frames.py). Cada una tiene
/// 4 cuadros en `assets/sprites/<asset>_<n>.png`.
enum CharacterPose {
  ecoIdle(Character.eco, 'eco_idle'),
  ecoWalk(Character.eco, 'eco_walk'),
  ecoHappy(Character.eco, 'eco_happy'),
  ecoDoubt(Character.eco, 'eco_doubt'),
  ecoCoins(Character.eco, 'eco_coins'),
  ecoSleep(Character.eco, 'eco_sleep'),
  ecoApple(Character.eco, 'eco_apple'),
  ecoSurprise(Character.eco, 'eco_surprise'),
  ecoNotebook(Character.eco, 'eco_notebook'),
  ecoPoint(Character.eco, 'eco_point'),
  ecoWave(Character.eco, 'eco_wave'),
  saurioIdle(Character.saurio, 'saurio_idle'),
  saurioWalk(Character.saurio, 'saurio_walk'),
  saurioIdea(Character.saurio, 'saurio_idea'),
  saurioCalculator(Character.saurio, 'saurio_calculator'),
  saurioCelebrate(Character.saurio, 'saurio_celebrate'),
  saurioSleep(Character.saurio, 'saurio_sleep'),
  saurioRead(Character.saurio, 'saurio_read'),
  saurioSparkle(Character.saurio, 'saurio_sparkle'),
  saurioMagnifier(Character.saurio, 'saurio_magnifier'),
  saurioChart(Character.saurio, 'saurio_chart'),
  saurioCalendar(Character.saurio, 'saurio_calendar'),
  saurioPiggyBank(Character.saurio, 'saurio_piggy_bank');

  const CharacterPose(this.character, this.asset);

  static const frameCount = 4;

  final Character character;

  /// Prefijo de los archivos de cuadros.
  final String asset;

  List<String> get frames => [
    for (var i = 0; i < frameCount; i++) 'assets/sprites/${asset}_$i.png',
  ];
}
