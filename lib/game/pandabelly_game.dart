import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter/services.dart';
import 'constants.dart';
import 'models/game_state.dart';
import 'loaders/game_data.dart';
import 'loaders/audio_manager.dart';

final _random = math.Random();

class PandabellyGame extends FlameGame {
  final GameData gameData = GameData();
  final GameState gameState = GameState();
  final AudioManager audio = AudioManager();

  bool assetsReady = false;
  bool loadingError = false;
  bool started = false;
  bool gameOver = false;
  bool runEnded = false;

  int score = 0;
  int bestScore = 0;
  int heightScore = 0;
  int bambooScore = 0;
  int combo = 1;
  double comboTimer = 0;
  double cameraY = 0;
  double highestPlatformY = 0;
  int currentLevel = 0;
  int lastAnnouncedLevel = 0;
  double shake = 0;

  double skillCharge = 0;
  double shieldTimer = 0;
  double slowMistTimer = 0;
  double magnetTimer = 0;
  double goldenTimer = 0;
  double rocketTimer = 0;
  int queuedLevel = -1;
  int _rocketPickupIndex = 2;
  int _pickupCount = 0;

  int selectedSkinIndex = 0;
  int bambooCoins = 0;
  int runCoins = 0;
  int heartsOwned = 3;
  int runHp = 3;
  bool fullSkillBoost = false;
  bool zombieReviveAvailable = false;
  Set<String> purchasedSkinIds = {'classic'};

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool muted = false;
  bool hasSeenTutorial = false;
  @override
  bool paused = false;

  double _skillCooldown = 0;
  double _currentTime = 0;
  double toastTimer = 0;
  String toastMessage = '';
  String overlayState = 'loading';
  String overlayReason = '';

  final Paint _bgFillPaint = Paint()..color = const Color(0xFF12382F);
  final Paint _hazePaint = Paint();
  final Paint _mistPaint = Paint();
  final Paint _emptyPaint = Paint();
  final Paint _shieldPaint = Paint()
    ..color = const Color(0x85D7F5FF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  final Paint _shieldPickupPaint = Paint()
    ..color = const Color(0xAA44DDFF)
    ..style = PaintingStyle.fill;
  final Paint _goldenPaint = Paint()
    ..color = const Color(0x85FFE777)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  final Paint _particlePaint = Paint();
  final Map<String, List<String>> _sortedSpriteKeys = {};
  int _cachedLevelForHaze = -1;
  ui.Gradient? _cachedHazeGradient;
  double _cachedSizeYForHaze = 0;
  Rect _fullRect = Rect.zero;

  double juiceIntensity = 1;
  double gravity = 1900;
  double launchPower = 820;
  double moveSpeed = 620;
  double platformGap = 156;
  double mistRiseSpeed = 34;
  double waspChance = 0.33;

  final ValueNotifier<int> scoreNotifier = ValueNotifier(0);
  final ValueNotifier<int> bestScoreNotifier = ValueNotifier(0);
  final ValueNotifier<int> comboNotifier = ValueNotifier(1);
  final ValueNotifier<int> levelNotifier = ValueNotifier(1);
  final ValueNotifier<int> coinNotifier = ValueNotifier(0);
  final ValueNotifier<int> heartsNotifier = ValueNotifier(1);
  final ValueNotifier<double> skillChargeNotifier = ValueNotifier(0);
  final ValueNotifier<String> skillNameNotifier = ValueNotifier('Leaf Shield');
  final ValueNotifier<bool> skillReadyNotifier = ValueNotifier(false);
  final ValueNotifier<String> toastNotifier = ValueNotifier('');
  final ValueNotifier<String> overlayStateNotifier = ValueNotifier('loading');
  final ValueNotifier<String> overlayTitleNotifier = ValueNotifier('');
  final ValueNotifier<String> overlayCopyNotifier = ValueNotifier('');
  final ValueNotifier<String> overlayScoreNotifier = ValueNotifier('');
  final ValueNotifier<List<SkinData>> skinsNotifier = ValueNotifier(skins.toList());
  final ValueNotifier<int> skinIndexNotifier = ValueNotifier(0);
  final ValueNotifier<Set<String>> purchasedSkinIdsNotifier = ValueNotifier({'classic'});
  final ValueNotifier<bool> skillsEnabledNotifier = ValueNotifier(false);
  final ValueNotifier<bool> shopOpenNotifier = ValueNotifier(false);
  final ValueNotifier<bool> bgmEnabledNotifier = ValueNotifier(true);
  final ValueNotifier<bool> sfxEnabledNotifier = ValueNotifier(true);
  final ValueNotifier<bool> mutedNotifier = ValueNotifier(false);
  final ValueNotifier<bool> pausedNotifier = ValueNotifier(false);
  final ValueNotifier<bool> tutorialNotifier = ValueNotifier(false);
  final ValueNotifier<double> levelProgressNotifier = ValueNotifier(0);

  SkinData get skin => skins[selectedSkinIndex];

  double playerRadius = 40;
  double px = 0, py = 0, pvx = 0, pvy = 0, previousY = 0;
  double pSquash = 0, pTilt = 0;

  final List<PlatformData> platforms = [];
  final List<PickupData> pickups = [];
  final List<EnemyData> enemies = [];
  final List<ParticleData> particles = [];

  bool pointerActive = false;
  double pointerX = 0;

  GameLane lane() {
    final lw = math.min(size.x * 0.96, 520.0);
    return GameLane((size.x - lw) / 2, (size.x + lw) / 2, lw);
  }

  @override
  Future<void> onLoad() async {
    try {
      await gameData.loadAll();
      await gameState.load();
      await audio.init();
      _loadStateFromGameState();
      assetsReady = true;
      loadingError = false;
    } catch (e) {
      loadingError = true;
      overlayState = 'error';
      _notifyOverlay();
      return;
    }

    playerRadius = clamp(size.x * 0.064, 21, 36);
    resetWorld();
    _updateAllNotifiers();
    overlayState = 'ready';
    _notifyOverlay();
    if (bgmEnabled) audio.startBgm();
    if (!hasSeenTutorial) tutorialNotifier.value = true;
  }

  void _loadStateFromGameState() {
    bestScore = gameState.bestScore;
    selectedSkinIndex = gameState.selectedSkinIndex;
    bambooCoins = gameState.bambooCoins;
    heartsOwned = gameState.heartsOwned;
    fullSkillBoost = gameState.fullSkillBoost;
    purchasedSkinIds = Set<String>.from(gameState.purchasedSkinIds);
    bgmEnabled = gameState.bgmEnabled;
    sfxEnabled = gameState.sfxEnabled;
    muted = gameState.muted;
    mutedNotifier.value = muted;
    hasSeenTutorial = gameState.hasSeenTutorial;
  }

  void saveState() {
    _saveState();
  }

  void _saveState() {
    gameState.bestScore = bestScore;
    gameState.selectedSkinIndex = selectedSkinIndex;
    gameState.bambooCoins = bambooCoins;
    gameState.heartsOwned = heartsOwned;
    gameState.fullSkillBoost = fullSkillBoost;
    gameState.bgmEnabled = bgmEnabled;
    gameState.sfxEnabled = sfxEnabled;
    gameState.muted = muted;
    gameState.hasSeenTutorial = hasSeenTutorial;
    gameState.purchasedSkinIds = Set<String>.from(purchasedSkinIds);
    gameState.save();
  }

  void resetWorld() {
    if (size.x <= 0 || size.y <= 0) return;
    final playLane = lane();
    playerRadius = clamp(size.x * 0.092, 30, 52);

    px = size.x / 2;
    py = -playerRadius;
    previousY = -playerRadius;
    pvx = 0;
    pvy = 0;
    pSquash = 0;
    pTilt = 0;

    platforms.clear();
    pickups.clear();
    enemies.clear();
    particles.clear();

    heightScore = 0;
    bambooScore = 0;
    runCoins = 0;
    score = 0;
    combo = 1;
    comboTimer = 0;
    skillCharge = 0;
    runHp = heartsOwned;
    zombieReviveAvailable = false;
    shieldTimer = 0;
    slowMistTimer = 0;
    magnetTimer = 0;
    goldenTimer = 0;
    rocketTimer = 0;
    shake = 0;
    toastTimer = 0;
    currentLevel = 0;
    lastAnnouncedLevel = 0;
    highestPlatformY = 0;
    cameraY = -size.y * 0.62;
    _mistY = cameraY + size.y * 1.22;
    runEnded = false;

    _pickupCount = 0;
    _rocketPickupIndex = _random.nextInt(3) + 2;
    _addPlatform(size.x / 2, 0, clamp(playLane.width * 0.56, 170, 285), true);
    while (highestPlatformY > cameraY - size.y * 1.45) {
      _addNextPlatform();
    }
    _updateAllNotifiers();
  }

  void _addPlatform(double x, double y, double w, bool safe) {
    final levelIndex = (math.max(0, -y) / 900).floor().clamp(0, levelCount - 1);
    platforms.add(PlatformData(x, y, w * skin.platformMul, safe, levelIndex));
    highestPlatformY = math.min(highestPlatformY, y);

    if (safe) return;
    _pickupCount++;

    final platformDifficulty = math.min(1.0, math.max(0, -y / 2600));
    final sign = _random.nextDouble() < 0.52 ? -1.0 : 1.0;
    var pickupX = x + sign * w * clamp(0.32 + _random.nextDouble() * 0.2, 0.28, 0.52);
    pickupX = clamp(pickupX, lane().left + 26, lane().right - 26);
    final isRocketPickup = _pickupCount == _rocketPickupIndex;
    final r = _random.nextDouble();
    final isShieldPickup = !isRocketPickup && r < 0.05;
    final isHealPickup = !isRocketPickup && !isShieldPickup && r < 0.07;
    pickups.add(PickupData(
      pickupX,
      y - clamp(size.x * 0.17, 56, 82),
      clamp(size.x * 0.046, 18, 28),
    )..isRocket = isRocketPickup
     ..isShield = isShieldPickup
     ..isHeal = isHealPickup);

    final enemyChance = waspChance * 0.75 + levelIndex * 0.075 + platformDifficulty * 0.2;
    if (_random.nextDouble() < enemyChance) {
      final count = 1 + (levelIndex > 5 && _random.nextDouble() < 0.32 ? 1 : 0);
      for (int i = 0; i < count; i++) {
        _spawnEnemyNearPlatform(x, y, w, levelIndex, i);
      }
    }
  }

  void _spawnEnemyNearPlatform(double x, double y, double w, int levelIndex, int offset) {
    final maxType = clampInt(levelIndex ~/ 2 + 1, 1, enemyTypes.length);
    final type = enemyTypes[_random.nextInt(maxType)];
    final sign = _random.nextDouble() < 0.5 ? -1.0 : 1.0;
    final bx = clamp(x + sign * w * (0.72 + offset * 0.22), lane().left + 38, lane().right - 38);
    final ey = y - clamp(size.x * (type == 'spike_bamboo' ? 0.03 : 0.12), 24, 66);
    final amp = type == 'spike_bamboo' ? 0.0 : clamp(size.x * (0.06 + _random.nextDouble() * 0.08 + levelIndex * 0.006), 22, 70);
    final spd = 1.05 + _random.nextDouble() * 0.78 + levelIndex * 0.12;
    final ph = _random.nextDouble() * math.pi * 2;
    final er = clamp(size.x * (type == 'spike_bamboo' ? 0.06 : 0.052), 20, 34);
    enemies.add(EnemyData(type, bx, ey, bx, amp, spd, ph, er));
  }

  void _addNextPlatform() {
    final playLane = lane();
    final difficulty = math.min(1.0, math.max(0, -highestPlatformY / 3200));
    final gapScale = clamp(size.x / 390, 0.86, 1.08);
    final gap = platformGap * gapScale + _random.nextDouble() * 24 + difficulty * 38;
    final y = highestPlatformY - gap;
    final w = clamp(playLane.width * (0.47 - difficulty * 0.18), 104, 245);
    final x = playLane.left + w / 2 + _random.nextDouble() * (playLane.width - w);
    _addPlatform(x, y, w, false);
  }

  void beginRun() {
    if (!assetsReady) return;
    resetWorld();
    if (queuedLevel >= 0) {
      currentLevel = queuedLevel.clamp(0, levelCount - 1);
      bambooScore = currentLevel * levelStep + 1;
      heightScore = 0;
      score = bambooScore;
      lastAnnouncedLevel = currentLevel;
      queuedLevel = -1;
    }
    started = true;
    gameOver = false;
    runEnded = false;
    pointerActive = false;
    audio.playStart();
    runHp = heartsOwned;
    zombieReviveAvailable = skin.id == 'zombie';
    if (fullSkillBoost) {
      skillCharge = 100;
      fullSkillBoost = false;
      _saveState();
    }
    pvy = -launchPower * skin.jumpMul * 0.92;
    overlayState = 'hidden';
    _showToast('${skin.name}: ${skin.skill}', 1.2);
    _notifyOverlay();
    _updateAllNotifiers();
  }

  void endRun(String reason) {
    if (runEnded) return;
    runEnded = true;
    gameOver = true;
    started = false;
    pointerActive = false;
    audio.playDeath();
    HapticFeedback.heavyImpact();
    shake = math.max(shake, 16 * juiceIntensity);
    final isNewBest = _saveAndSubmit(score);
    if (isNewBest) audio.playBestScore();
    overlayState = 'gameover';
    overlayReason = reason;
    _notifyOverlay();
    skillsEnabledNotifier.value = false;
  }

  void handleDeath(String reason) {
    if (runEnded || gameOver) return;
    if (runHp > 1) {
      runHp -= 1;
      audio.playHeartLost();
      _respawnPlayer(reason, false);
      return;
    }
    if (skin.id == 'zombie' && zombieReviveAvailable) {
      zombieReviveAvailable = false;
      _respawnPlayer(reason, true);
      return;
    }
    endRun(reason);
  }

  void _respawnPlayer(String reason, bool free) {
    final safeY = cameraY + size.y * 0.58;
    final playLane = lane();
    _addPlatform(size.x / 2, safeY + playerRadius * 1.1, clamp(playLane.width * 0.56, 175, 285), true);
    px = size.x / 2;
    py = safeY - playerRadius;
    previousY = py;
    pvx = 0;
    pvy = -launchPower * skin.jumpMul * 0.88;
    _mistY = math.max(_mistY, py + size.y * 0.88);
    enemies.removeWhere((e) => (e.y - py).abs() > size.y * 0.45);
    shieldTimer = math.max(shieldTimer, 2.4);
    shake = math.max(shake, 10 * juiceIntensity);
    _spawnBurst(px, py, free ? _hexColor('89ff9a') : _hexColor('ff8d8d'), 22);
    _showToast(free ? '$reason · zombie revive' : '$reason · HP $runHp', 1.2);
    _updateAllNotifiers();
  }

  void _spawnBurst(double x, double y, Color color, int amount) {
    for (int i = 0; i < (amount * juiceIntensity).round(); i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = 55 + _random.nextDouble() * 135;
      particles.add(ParticleData(
        x, y,
        math.cos(angle) * speed, math.sin(angle) * speed - 45,
        0.55 + _random.nextDouble() * 0.32, 0.8,
        3 + _random.nextDouble() * 5,
        color,
        _random.nextDouble() < 0.28,
        _random.nextDouble() * math.pi * 2,
      ));
    }
  }

  static Color _hexColor(String hex) {
    return Color(int.parse('FF$hex', radix: 16));
  }

  double _mistY = 0;

  void useSkill() {
    if (!started || gameOver || skillCharge < 100 || _skillCooldown > 0) return;
    final activeSkin = skin;
    skillCharge = 0;
    _skillCooldown = 0.15;
    audio.playSkillUse();
    shake = math.max(shake, 6 * juiceIntensity);

    switch (activeSkin.power) {
      case 'shield':
        shieldTimer = 4.2;
        _showToast('${activeSkin.name} shield', 1);
      case 'mist':
        slowMistTimer = 5.5;
        _mistY += size.y * 0.18;
        _showToast('Mist pushed back', 1);
      case 'score':
        bambooScore += 120 + combo * 25;
        combo = clampInt(combo + 2, 1, 9);
        _showToast('Snack Rush +score', 1);
      case 'dash':
        pvy = -launchPower * activeSkin.jumpMul * 1.45;
        py -= 34;
        shieldTimer = math.max(shieldTimer, 1.1);
        _showToast('Shadow Dash', 0.9);
      case 'magnet':
        magnetTimer = 6;
        _showToast('Petal Magnet', 1);
      case 'clear':
        for (final e in enemies) {
          e.stunned = 3.6;
        }
        enemies.removeWhere((e) => (e.y - py).abs() > size.y * 0.52);
        _spawnBurst(px, py, _hexColor('95e7ff'), 22);
        _showToast('Thunder clears path', 1);
      case 'platform':
        _addPlatform(px, py + playerRadius * 1.35, clamp(lane().width * 0.5, 155, 260), true);
        _showToast('Perch grown', 1);
      case 'combo':
        goldenTimer = 6;
        combo = 9;
        comboTimer = 6;
        _showToast('Golden combo ×9', 1);
      case 'fire':
        enemies.removeWhere((e) => distance(px, py, e.x, e.y) > size.x * 0.55);
        pvy = math.min(pvy, -launchPower * activeSkin.jumpMul * 1.2);
        _spawnBurst(px, py, _hexColor('ff9e47'), 26);
        _showToast('Ember Wave', 1);
      case 'zombie':
        zombieReviveAvailable = true;
        shieldTimer = math.max(shieldTimer, 3.2);
        _mistY += size.y * 0.12;
        pvy = math.min(pvy, -launchPower * activeSkin.jumpMul * 1.08);
        _spawnBurst(px, py, _hexColor('83ff8f'), 24);
        _showToast('Grave Bounce ready', 1);
    }
    _updateAllNotifiers();
  }

  void _gameUpdate(double dt, double time) {
    previousY = py;

    final dir = pointerActive ? (pointerX < size.x * 0.5 ? -1.0 : 1.0) : 0.0;
    final targetVx = dir * moveSpeed * skin.speedMul;
    pvx = lerp(pvx, targetVx, pointerActive ? 0.22 : 0.08);
    pvy += gravity * dt;
    px += pvx * dt;
    py += pvy * dt;
    pSquash = lerp(pSquash, 0, 0.14);
    pTilt = lerp(pTilt, clamp(pvx / (moveSpeed * skin.speedMul), -1, 1) * 0.18, 0.12);

    final playLane = lane();
    final minX = playLane.left + playerRadius * 0.58;
    final maxX = playLane.right - playerRadius * 0.58;
    if (px < minX || px > maxX) {
      px = clamp(px, minX, maxX);
      pvx *= -0.4;
      shake = math.max(shake, 2 * juiceIntensity);
    }

    if (magnetTimer > 0) {
      for (final p in pickups) {
        if (p.taken) continue;
        final dx = px - p.x;
        final dy = py - p.y;
        final hypo = math.sqrt(dx * dx + dy * dy);
        final pull = clamp(1 - hypo / 260, 0, 1) * 6.2;
        p.x += dx * pull * dt;
        p.y += dy * pull * dt;
      }
    }

    if (pvy > 0) {
      for (final platform in platforms) {
        final prevBottom = previousY + playerRadius;
        final bottom = py + playerRadius;
        final withinX = px > platform.x - platform.w / 2 - playerRadius * 0.3 &&
            px < platform.x + platform.w / 2 + playerRadius * 0.3;
        if (prevBottom <= platform.y && bottom >= platform.y && withinX) {
          py = platform.y - playerRadius;
          pvy = -launchPower * skin.jumpMul * (1 + math.min(combo - 1, 8) * 0.024);
          pSquash = 1;
          audio.playJump();
          skillCharge = clamp(skillCharge + 8 * skin.chargeRate, 0, 100);
          shake = math.max(shake, 3.2 * juiceIntensity);
          _spawnBurst(px, platform.y - 4, _hexColor('d9f97d'), 6);
        }
      }
    }

    for (final p in pickups) {
      if (p.taken) continue;
      p.phase += dt * 3.2;
      if (distance(px, py, p.x, p.y) < playerRadius + p.radius * 0.82) {
        p.taken = true;
        combo = clampInt(combo + 1, 1, 9);
        comboTimer = 4.8 * skin.comboMul;
        audio.playPickup();
        if (combo > 1) audio.playCombo();
        final scoreGain = ((10 * combo + currentLevel * 4) * skin.scoreMul * (goldenTimer > 0 ? 1.4 : 1)).floor();
        final coinGain = math.max(1, ((4 + currentLevel + combo * 0.6) * (skin.id == 'ginger' ? 1.25 : 1)).floor());
        bambooScore += scoreGain;
        bambooCoins += coinGain;
        runCoins += coinGain;
        skillCharge = clamp(skillCharge + 16 * skin.chargeRate, 0, 100);
        pvy -= 34 + combo * 5;
        shake = math.max(shake, 4.5 * juiceIntensity);
        _spawnBurst(p.x, p.y, _hexColor('ffe778'), 14);
        if (p.isRocket) {
          rocketTimer = 0.3;
          shieldTimer = math.max(shieldTimer, 2);
          pvy = -launchPower * skin.jumpMul * 3.2;
          shake = math.max(shake, 14 * juiceIntensity);
          _spawnBurst(p.x, p.y, _hexColor('95e7ff'), 30);
          audio.playSkillUse();
          _showToast('Rocket boost! +$coinGain bamboo', 1);
        } else if (p.isShield) {
          shieldTimer = math.max(shieldTimer, 4);
          shake = math.max(shake, 8 * juiceIntensity);
          _spawnBurst(p.x, p.y, _hexColor('7dd3ff'), 20);
          audio.playSkillUse();
          _showToast('Shield! +$coinGain bamboo', 1);
        } else if (p.isHeal) {
          runHp = clampInt(runHp + 1, 1, heartsOwned);
          shake = math.max(shake, 6 * juiceIntensity);
          _spawnBurst(p.x, p.y, _hexColor('7dff9a'), 20);
          audio.playSkillUse();
          _showToast('Heal! +1 HP · +$coinGain bamboo', 1);
        } else {
          _showToast('+$coinGain bamboo · ×$combo', 0.9);
        }
      }
    }

    for (final enemy in enemies) {
      if (enemy.stunned > 0) {
        enemy.stunned -= dt;
      } else if (enemy.type == 'thorn_orb') {
        enemy.x = enemy.baseX + math.sin(time * enemy.speed + enemy.phase) * enemy.amp * 0.7;
        enemy.y += math.sin(time * 2.4 + enemy.phase) * dt * 14;
      } else if (enemy.type != 'spike_bamboo') {
        enemy.x = enemy.baseX + math.sin(time * enemy.speed + enemy.phase) * enemy.amp;
      }
      if (shieldTimer <= 0 && distance(px, py, enemy.x, enemy.y) < playerRadius * 0.72 + enemy.radius * 0.62) {
        audio.playHit();
        HapticFeedback.mediumImpact();
        handleDeath(enemy.type == 'spike_bamboo' ? 'Bamboo spike' : 'Enemy hit');
        return;
      }
    }

    comboTimer -= dt;
    shieldTimer = math.max(0, shieldTimer - dt);
    slowMistTimer = math.max(0, slowMistTimer - dt);
    magnetTimer = math.max(0, magnetTimer - dt);
    goldenTimer = math.max(0, goldenTimer - dt);
    if (comboTimer <= 0) combo = 1;

    heightScore = heightScore > (math.max(0, -py) / 10).floor() ? heightScore : (math.max(0, -py) / 10).floor();
    final targetCameraY = py - size.y * 0.46;
    if (targetCameraY < cameraY) cameraY = lerp(cameraY, targetCameraY, 0.11);

    final difficulty = levelDifficulty();
    final mistMul = skin.mistMul * (slowMistTimer > 0 ? 0.45 : 1);
    final mistSpeed = mistRiseSpeed * mistMul * (1 + math.min(heightScore / 220, 1.5) + difficulty * 0.85);
    _mistY -= mistSpeed * dt;
    _mistY = math.min(_mistY, cameraY + size.y + 92);

    while (highestPlatformY > cameraY - size.y * 0.8) {
      _addNextPlatform();
    }

    final lowerCull = cameraY + size.y + 250;
    platforms.removeWhere((p) => p.y >= lowerCull);
    pickups.removeWhere((p) => p.y >= lowerCull || p.taken);
    enemies.removeWhere((e) => e.y >= lowerCull);

    for (final p in particles) {
      p.life -= dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 240 * dt;
    }
    particles.removeWhere((p) => p.life <= 0);

    shake = math.max(0, shake - dt * 24);

    final prevLevel = currentLevel;
    score = (heightScore + bambooScore).clamp(0, 999999999);
    currentLevel = levelFromScore(score);
    if (started && currentLevel != prevLevel && currentLevel > lastAnnouncedLevel) {
      lastAnnouncedLevel = currentLevel;
      audio.playLevelUp();
      _showToast('Level ${currentLevel + 1}: ${levelNames[currentLevel]}', 1.5);
      shake = math.max(shake, 5 * juiceIntensity);
    }

    _updateAllNotifiers();

    if (py + playerRadius * 0.82 > _mistY) {
      handleDeath('Mist caught you');
    }
  }

  int levelFromScore(int scoreValue) => (scoreValue ~/ levelStep).clamp(0, levelCount - 1);
  double levelDifficulty() => currentLevel / (levelCount - 1);

  bool _saveAndSubmit(int runScore) {
    final isNewBest = runScore > bestScore;
    bestScore = math.max(bestScore, runScore.clamp(0, 999999999));
    _saveState();
    return isNewBest;
  }

  void _showToast(String message, double seconds) {
    toastMessage = message;
    toastTimer = seconds;
    toastNotifier.value = message;
  }

  void _notifyOverlay() {
    overlayStateNotifier.value = overlayState;
    if (overlayState == 'loading') {
      overlayTitleNotifier.value = 'Zombie Shop';
      overlayCopyNotifier.value = 'Loading skins...';
      overlayScoreNotifier.value = '';
    } else if (overlayState == 'error') {
      overlayTitleNotifier.value = 'Zombie Shop';
      overlayCopyNotifier.value = 'Art failed — tap to retry';
      overlayScoreNotifier.value = '';
    } else if (overlayState == 'gameover') {
      overlayTitleNotifier.value = overlayReason.isNotEmpty ? overlayReason : 'Mist caught you';
      overlayCopyNotifier.value = 'Tap to retry';
      overlayScoreNotifier.value = 'Score $score · +$runCoins bamboo · Best $bestScore';
    } else if (overlayState == 'ready') {
      overlayTitleNotifier.value = 'Zombie Shop';
      overlayCopyNotifier.value = 'Tap to start · ${skin.name}: ${skin.buff}';
      overlayScoreNotifier.value = bestScore > 0 ? 'Best $bestScore' : 'Choose a skin below';
    }
  }

  void _updateAllNotifiers() {
    scoreNotifier.value = score;
    bestScoreNotifier.value = bestScore;
    comboNotifier.value = combo;
    levelNotifier.value = currentLevel + 1;
    coinNotifier.value = bambooCoins;
    heartsNotifier.value = runHp;
    final wasReady = skillReadyNotifier.value;
    skillChargeNotifier.value = skillCharge;
    skillReadyNotifier.value = skillCharge >= 100;
    if (!wasReady && skillCharge >= 100) audio.playSkillReady();
    skillNameNotifier.value = skin.skill;
    skinIndexNotifier.value = selectedSkinIndex;
    purchasedSkinIdsNotifier.value = Set<String>.from(purchasedSkinIds);
    skillsEnabledNotifier.value = started && !gameOver;
  }

  void openShop() {
    if (started && !gameOver) return;
    if (sfxEnabled) audio.playShopOpen();
    shopOpenNotifier.value = true;
  }

  void closeShop() {
    if (sfxEnabled) audio.playShopClose();
    shopOpenNotifier.value = false;
  }

  void toggleBgm() {
    bgmEnabled = !bgmEnabled;
    bgmEnabledNotifier.value = bgmEnabled;
    if (bgmEnabled) {
      audio.startBgm();
    } else {
      audio.stopBgm();
    }
    _saveState();
  }

  void toggleSfx() {
    sfxEnabled = !sfxEnabled;
    sfxEnabledNotifier.value = sfxEnabled;
    audio.sfxEnabled = sfxEnabled;
    _saveState();
  }

  void toggleMute() {
    muted = !muted;
    mutedNotifier.value = muted;
    sfxEnabled = !muted;
    sfxEnabledNotifier.value = sfxEnabled;
    audio.sfxEnabled = sfxEnabled;
    bgmEnabled = !muted;
    bgmEnabledNotifier.value = bgmEnabled;
    if (bgmEnabled) {
      audio.startBgm();
    } else {
      audio.stopBgm();
    }
    _saveState();
  }

  void togglePause() {
    if (gameOver) {
      paused = !paused;
      pausedNotifier.value = paused;
      return;
    }
    if (!started) {
      paused = !paused;
      pausedNotifier.value = paused;
      if (paused) {
        audio.pauseBgm();
      } else {
        audio.resumeBgm();
      }
      return;
    }
    paused = !paused;
    pausedNotifier.value = paused;
    if (paused) {
      audio.pauseBgm();
    } else {
      audio.resumeBgm();
    }
  }

  void dismissTutorial() {
    hasSeenTutorial = true;
    tutorialNotifier.value = false;
    _saveState();
  }

  void showTutorial() {
    tutorialNotifier.value = true;
  }

  void selectSkin(int index) {
    if (started && !gameOver) return;
    final nextSkin = skins[index];
    if (!purchasedSkinIds.contains(nextSkin.id)) {
      if (bambooCoins < nextSkin.cost) {
        audio.playButtonTap();
        _showToast('Need ${nextSkin.cost - bambooCoins} bamboo', 1);
        return;
      }
      bambooCoins -= nextSkin.cost;
      purchasedSkinIds.add(nextSkin.id);
      audio.playBuy();
      _showToast('${nextSkin.name} bought', 1.1);
    } else {
      audio.playButtonTap();
    }
    selectedSkinIndex = index;
    _saveState();
    resetWorld();
    overlayState = 'ready';
    _notifyOverlay();
    _updateAllNotifiers();
    _showToast('${skins[index].name}: ${skins[index].skill}', 1.1);
  }

  void buyHp() {
    if ((started && !gameOver) || heartsOwned >= 5) return;
    if (bambooCoins < hpPrice) {
      audio.playButtonTap();
      _showToast('Need ${hpPrice - bambooCoins} bamboo', 1);
      return;
    }
    bambooCoins -= hpPrice;
    heartsOwned = clampInt(heartsOwned + 1, 1, 5);
    runHp = heartsOwned;
    audio.playBuy();
    _saveState();
    _updateAllNotifiers();
    _showToast('HP upgraded $heartsOwned/5', 1.1);
  }

  void addUnlimitedMoney() {
    bambooCoins = 999999;
    _saveState();
    _updateAllNotifiers();
    _showToast('Unlimited money!', 1);
  }

  void skipToLevel(int level) {
    if (started && !gameOver) return;
    queuedLevel = level.clamp(0, levelCount - 1);
    _showToast('Start at ${levelNames[queuedLevel]}', 1);
  }

  void buyFullSkill() {
    if ((started && !gameOver) || fullSkillBoost) return;
    if (bambooCoins < fullSkillPrice) {
      audio.playButtonTap();
      _showToast('Need ${fullSkillPrice - bambooCoins} bamboo', 1);
      return;
    }
    bambooCoins -= fullSkillPrice;
    fullSkillBoost = true;
    audio.playBuy();
    _saveState();
    _updateAllNotifiers();
    _showToast('Next run starts full skill', 1.2);
  }

  void reloadAssets() async {
    try {
      await gameData.loadAll();
      assetsReady = true;
      loadingError = false;
      resetWorld();
      overlayState = 'ready';
      _notifyOverlay();
    } catch (_) {
      loadingError = true;
      overlayState = 'error';
      _notifyOverlay();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!assetsReady) return;
    if (paused) return;

    _currentTime = DateTime.now().millisecondsSinceEpoch / 1000.0;
    if (_skillCooldown > 0) _skillCooldown = math.max(0, _skillCooldown - dt);
    if (started && !gameOver && !runEnded) {
      _gameUpdate(dt, _currentTime);
    }
    if (toastTimer > 0) {
      toastTimer -= dt;
      if (toastTimer <= 0) toastNotifier.value = '';
    }
    final progress = (score % levelStep) / levelStep;
    levelProgressNotifier.value = progress;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    _fullRect = Rect.fromLTWH(0, 0, w, h);
    canvas.save();
    canvas.drawRect(_fullRect, _bgFillPaint);

    if (!assetsReady) {
      canvas.restore();
      return;
    }

    if (shake > 0) {
      final amount = shake * juiceIntensity;
      canvas.translate(
        (_random.nextDouble() - 0.5) * amount,
        (_random.nextDouble() - 0.5) * amount,
      );
    }

    _drawBackground(canvas);
    _drawPickups(canvas);
    _drawEnemies(canvas);
    _drawPlatforms(canvas);
    _drawParticles(canvas);
    _drawPlayer(canvas);
    _drawMist(canvas);

    canvas.restore();
  }

  void _drawBackground(Canvas canvas) {
    final image = gameData.getLevelBg(currentLevel);
    final scale = math.max(size.x / image.width, size.y / image.height);
    final drawW = image.width * scale;
    final drawH = image.height * scale;
    final sway = math.sin(cameraY * 0.003) * 8;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH((size.x - drawW) / 2 + sway, (size.y - drawH) / 2, drawW, drawH),
      _emptyPaint,
    );
    if (_cachedLevelForHaze != currentLevel || _cachedSizeYForHaze != size.y) {
      _cachedLevelForHaze = currentLevel;
      _cachedSizeYForHaze = size.y;
      _cachedHazeGradient = ui.Gradient.linear(
        const Offset(0, 0), Offset(0, size.y),
        [
          currentLevel >= 8 ? const Color.fromRGBO(255, 225, 190, 0.13) : const Color.fromRGBO(178, 255, 184, 0.12),
          const Color.fromRGBO(7, 43, 35, 0.04),
          currentLevel >= 6 ? const Color.fromRGBO(54, 18, 36, 0.26) : const Color.fromRGBO(5, 25, 28, 0.24),
        ],
        const [0, 0.55, 1],
      );
    }
    _hazePaint.shader = _cachedHazeGradient;
    canvas.drawRect(_fullRect, _hazePaint);
  }

  void _drawPlatforms(Canvas canvas) {
    for (final p in platforms) {
      final sy = p.y - cameraY;
      if (sy < -90 || sy > size.y + 100) continue;
      final sprite = gameData.getPlatformFrame(p.levelIndex);
      final h = clamp(p.w * 0.28, 34, 76);
      sprite.render(canvas, position: Vector2(p.x - p.w / 2, sy - h * 0.55), size: Vector2(p.w, h));
    }
  }

  void _drawPickups(Canvas canvas) {
    final sprite = gameData.getObjectFrame('golden_shoot');
    for (final p in pickups) {
      if (p.taken) continue;
      final sy = p.y - cameraY + math.sin(_currentTime * 4 + p.phase) * 4;
      if (sy < -80 || sy > size.y + 80) continue;
      if (p.isRocket) {
        _drawRocket(canvas, p.x, sy, p.radius);
      } else if (p.isShield) {
        final sz = p.radius * 2.8;
        final glow = math.sin(_currentTime * 3 + p.x) * 0.3 + 0.5;
        _shieldPickupPaint.color = Color.fromRGBO(68, 221, 255, (0.08 * glow).clamp(0, 0.25));
        canvas.drawCircle(Offset(p.x, sy), sz * 0.7, _shieldPickupPaint);
        _shieldPickupPaint.color = Color.fromRGBO(68, 221, 255, (0.12 * glow).clamp(0, 0.35));
        canvas.drawCircle(Offset(p.x, sy), sz * 0.5, _shieldPickupPaint);
        final shieldSprite = gameData.shieldSprite;
        shieldSprite.render(canvas, position: Vector2(p.x - sz / 2, sy - sz / 2), size: Vector2(sz, sz));
      } else if (p.isHeal) {
        final healSprite = gameData.healSprite;
        final sz = p.radius * 2.8;
        healSprite.render(canvas, position: Vector2(p.x - sz / 2, sy - sz / 2), size: Vector2(sz, sz));
      } else {
        final sz = p.radius * 2.25;
        sprite.render(canvas, position: Vector2(p.x - sz / 2, sy - sz / 2), size: Vector2(sz, sz));
      }
    }
  }

  void _drawRocket(Canvas canvas, double x, double y, double r) {
    final sprite = gameData.rocketSprite;
    final sz = r * 2.8;
    sprite.render(canvas, position: Vector2(x - sz / 2, y - sz / 2), size: Vector2(sz, sz));
  }

  void _drawEnemies(Canvas canvas) {
    for (final enemy in enemies) {
      final sy = enemy.y - cameraY;
      if (sy < -100 || sy > size.y + 100) continue;
      final sprite = gameData.getEnemyFrame(enemy.type);
      final drawSize = enemy.type == 'spike_bamboo' ? enemy.radius * 2.75 : enemy.radius * 2.45;
      sprite.render(canvas, position: Vector2(enemy.x - drawSize / 2, sy - drawSize / 2), size: Vector2(drawSize, drawSize));
    }
  }

  void _drawPlayer(Canvas canvas) {
    final sprites = gameData.getSkinSprites(skin.id);
    final keys = _sortedSpriteKeys.putIfAbsent(skin.id, () => sprites.keys.toList()..sort());
    if (keys.isEmpty) return;

    int phaseIdx = (keys.length >= 2) ? 2 : 1;
    if (pvy > 160) {
      phaseIdx = math.min(keys.length, 4);
    } else if (pvy < -360) {
      phaseIdx = math.min(keys.length, 3);
    } else {
      phaseIdx = math.min(keys.length, 2);
    }
    phaseIdx = phaseIdx.clamp(1, keys.length);

    final String frameKey;
    if (skin.id == 'zombie') {
      final zk = keys[phaseIdx - 1 < keys.length ? phaseIdx - 1 : 0];
      frameKey = zk;
    } else {
      frameKey = '${skin.id}_$phaseIdx';
    }
    final sprite = sprites[frameKey] ?? sprites.values.first;

    final sy = py - cameraY;
    final scale = (playerRadius * 2.45) / sprite.srcSize.x;
    final squashX = 1 + pSquash * 0.35;
    final squashY = 1 - pSquash * 0.25;
    final drawW = sprite.srcSize.x * scale * squashX;
    final drawH = sprite.srcSize.y * scale * squashY;

    if (shieldTimer > 0) {
      _shieldPickupPaint.color = Color.fromRGBO(68, 221, 255, (0.12 + math.sin(_currentTime * 3) * 0.06).clamp(0, 0.3));
      canvas.drawCircle(Offset(px, sy + playerRadius * 0.18), playerRadius * 1.45, _shieldPickupPaint);
      canvas.drawCircle(Offset(px, sy + playerRadius * 0.18), playerRadius * 1.25, _shieldPaint);
    }
    if (goldenTimer > 0) {
      canvas.drawCircle(Offset(px, sy + playerRadius * 0.18), playerRadius * 1.25, _goldenPaint);
    }

    canvas.save();
    canvas.translate(px, sy + playerRadius * 0.95);
    canvas.rotate(pTilt);
    canvas.scale(squashX, squashY);
    sprite.render(canvas, position: Vector2(-drawW / (2 * squashX), -drawH / squashY), size: Vector2(drawW / squashX, drawH / squashY));
    canvas.restore();
  }

  void _drawParticles(Canvas canvas) {
    final leafSprite = gameData.getObjectFrame('leaf_burst');
    for (final p in particles) {
      final sy = p.y - cameraY;
      final alpha = clamp(p.life / p.maxLife, 0, 1);
      canvas.save();
      if (p.isLeaf) {
        final sz = p.size * 4.4 * alpha;
        canvas.translate(p.x, sy);
        canvas.rotate(p.rot + alpha * 1.2);
        leafSprite.render(canvas, position: Vector2(-sz / 2, -sz / 2), size: Vector2(sz, sz));
      } else {
        _particlePaint.color = p.color.withValues(alpha: alpha);
        canvas.drawCircle(Offset(p.x, sy), p.size * alpha, _particlePaint);
      }
      canvas.restore();
    }
  }

  void _drawMist(Canvas canvas) {
    final screenY = _mistY - cameraY;
    final top = clamp(screenY, size.y * 0.08, size.y + 80);

    final gradient = ui.Gradient.linear(
      Offset(0, top - 80), Offset(0, size.y),
      [
        currentLevel >= 8 ? const Color.fromRGBO(255, 112, 78, 0) : const Color.fromRGBO(72, 221, 206, 0),
        currentLevel >= 8 ? const Color.fromRGBO(255, 112, 78, 0.32) : const Color.fromRGBO(72, 221, 206, 0.35),
        currentLevel >= 8 ? const Color.fromRGBO(215, 68, 62, 0.82) : const Color.fromRGBO(36, 174, 188, 0.88),
      ],
      const [0, 0.28, 1],
    );
    _mistPaint.shader = gradient;
    canvas.drawRect(Rect.fromLTWH(0, top - 80, size.x, size.y - top + 80), _mistPaint);

    final puffSprite = gameData.getObjectFrame('mist_puff');
    final puffSize = clamp(size.x * 0.38, 120, 210);
    for (double x = -puffSize * 0.35; x < size.x + puffSize; x += puffSize * 0.64) {
      final bob = math.sin(_currentTime * 1.8 + x * 0.013) * 9;
      puffSprite.render(canvas,
        position: Vector2(x, top - puffSize * 0.42 + bob),
        size: Vector2(puffSize, puffSize * 0.78),
      );
    }
  }

  void handleTap() {
    if (loadingError) {
      loadingError = false;
      overlayState = 'loading';
      _notifyOverlay();
      reloadAssets();
      return;
    }
    if (!assetsReady) return;
    if (!started || gameOver) beginRun();
  }

  void handlePanStart(double x) {
    pointerActive = true;
    pointerX = x;
    if (!started || gameOver) beginRun();
  }

  void handlePanUpdate(double x) {
    pointerX = x;
  }

  void handlePanEnd() {
    pointerActive = false;
  }
}

class GameLane {
  final double left, right, width;
  const GameLane(this.left, this.right, this.width);
}

class PlatformData {
  double x, y, w;
  bool safe;
  int levelIndex;
  PlatformData(this.x, this.y, this.w, this.safe, this.levelIndex);
}

class PickupData {
  double x, y, radius;
  bool taken = false;
  bool isRocket = false;
  bool isShield = false;
  bool isHeal = false;
  String spriteKey = '';
  double phase = _random.nextDouble() * math.pi * 2;
  PickupData(this.x, this.y, this.radius);
}

class EnemyData {
  String type;
  double x, y, baseX, amp, speed, phase, radius;
  double stunned = 0;
  EnemyData(this.type, this.x, this.y, this.baseX, this.amp, this.speed, this.phase, this.radius);
}

class ParticleData {
  double x, y, vx, vy, life, maxLife, size, rot;
  Color color;
  bool isLeaf;
  ParticleData(this.x, this.y, this.vx, this.vy, this.life, this.maxLife, this.size, this.color, this.isLeaf, this.rot);
}
