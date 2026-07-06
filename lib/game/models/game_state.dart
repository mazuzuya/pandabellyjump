import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class GameState {
  int bestScore = 0;
  int selectedSkinIndex = 0;
  int bambooCoins = 0;
  int heartsOwned = 3;
  bool fullSkillBoost = false;
  Set<String> purchasedSkinIds = {'classic'};
  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool muted = false;
  bool hasSeenTutorial = false;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('pandabelly_save');
      if (jsonStr == null) return;
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final version = data['version'] as int? ?? 0;
      if (version < 1 || version > saveVersion) return;

      bestScore = _safeInt(data['bestScore']);
      selectedSkinIndex = _safeInt(data['selectedSkinIndex']).clamp(0, skins.length - 1);
      bambooCoins = _safeInt(data['bambooCoins']);
      heartsOwned = _safeInt(data['heartsOwned']).clamp(1, 5);
      fullSkillBoost = data['fullSkillBoost'] == true;
      bgmEnabled = data['bgmEnabled'] != false;
      sfxEnabled = data['sfxEnabled'] != false;
      muted = data['muted'] == true;
      hasSeenTutorial = data['hasSeenTutorial'] == true;

      if (data['purchasedSkinIds'] is List) {
        final ids = (data['purchasedSkinIds'] as List).cast<String>();
        purchasedSkinIds = ids.where((id) => skins.any((s) => s.id == id)).toSet();
      }
      purchasedSkinIds.add('classic');
      purchasedSkinIds.add(skins[selectedSkinIndex].id);
    } catch (_) {}
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pandabelly_save', jsonEncode({
      'version': saveVersion,
      'bestScore': bestScore,
      'selectedSkinIndex': selectedSkinIndex,
      'bambooCoins': bambooCoins,
      'heartsOwned': heartsOwned,
      'fullSkillBoost': fullSkillBoost,
      'purchasedSkinIds': purchasedSkinIds.toList(),
      'bgmEnabled': bgmEnabled,
      'sfxEnabled': sfxEnabled,
      'hasSeenTutorial': hasSeenTutorial,
    }));
  }

  int _safeInt(dynamic val) {
    if (val is int) return val.clamp(0, 999999999);
    if (val is num) return val.toInt().clamp(0, 999999999);
    return 0;
  }
}
