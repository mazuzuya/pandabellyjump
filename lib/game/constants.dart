import 'dart:math' as math;

const saveVersion = 3;
const levelCount = 10;
const levelStep = 1000;
const hpPrice = 160;
const fullSkillPrice = 120;

const levelNames = [
  'Emerald', 'Rain', 'Gold', 'Moon', 'Sakura',
  'Storm', 'Thorn', 'Temple', 'Frost', 'Ember',
];

const enemyTypes = ['wasp', 'beetle', 'moth', 'thorn_orb', 'spike_bamboo'];

const frameUrls = {
  'objects': 'assets/json/bounce_object_atlas-transparent.frames.json',
  'skinsA': 'assets/json/panda_skins_a_sheet-transparent.frames.json',
  'skinsC': 'assets/json/panda_skins_c_sheet-transparent.frames.json',
  'skinsB': 'assets/json/panda_skins_b_sheet-transparent.frames.json',
  'zombie': 'assets/json/panda_zombie_sheet-transparent.frames.json',
  'platforms': 'assets/json/level_platform_atlas-transparent.frames.json',
  'enemies': 'assets/json/level_enemy_atlas-transparent.frames.json',
};

const imagePaths = {
  'objects': 'bounce_object_atlas-transparent.webp',
  'skinsA': 'panda_skins_a_sheet-transparent.webp',
  'skinsC': 'panda_skins_c_sheet-transparent.webp',
  'skinsB': 'panda_skins_b_sheet-transparent.webp',
  'zombie': 'panda_zombie_sheet-transparent.webp',
  'platforms': 'level_platform_atlas-transparent.webp',
  'enemies': 'level_enemy_atlas-transparent.webp',
  'levelBg1': 'level_bg_1.webp',
  'levelBg2': 'level_bg_2.webp',
  'levelBg3': 'level_bg_3.webp',
  'levelBg4': 'level_bg_4.webp',
  'levelBg5': 'level_bg_5.webp',
  'levelBg6': 'level_bg_6.webp',
  'levelBg7': 'level_bg_7.webp',
  'levelBg8': 'level_bg_8.webp',
  'levelBg9': 'level_bg_9.webp',
  'levelBg10': 'level_bg_10.webp',
  'rocket': 'rocket.png',
  'shield': 'shield.png',
  'heal': 'heal.png',
};

const levelBgKeys = [
  'levelBg1', 'levelBg2', 'levelBg3', 'levelBg4', 'levelBg5',
  'levelBg6', 'levelBg7', 'levelBg8', 'levelBg9', 'levelBg10',
];

class SkinData {
  final String id;
  final String name;
  final String shortName;
  final int cost;
  final String buff;
  final String skill;
  final double chargeRate;
  final double scoreMul;
  final double speedMul;
  final double jumpMul;
  final double mistMul;
  final double comboMul;
  final double platformMul;
  final String power;
  final String rarity;

  const SkinData({
    required this.id,
    required this.name,
    required this.shortName,
    required this.cost,
    required this.buff,
    required this.skill,
    required this.chargeRate,
    required this.scoreMul,
    required this.speedMul,
    required this.jumpMul,
    required this.mistMul,
    required this.comboMul,
    required this.platformMul,
    required this.power,
    this.rarity = 'none',
  });
}

const skins = [
  SkinData(id: 'classic', name: 'Classic', shortName: 'CL', cost: 0, buff: 'Balance', skill: 'Leaf Shield', chargeRate: 1, scoreMul: 1, speedMul: 1, jumpMul: 1, mistMul: 1, comboMul: 1, platformMul: 1, power: 'shield', rarity: 'none'),
  SkinData(id: 'sprout', name: 'Sprout', shortName: 'SP', cost: 80, buff: '+Wide', skill: 'Root Calm', chargeRate: 1, scoreMul: 1, speedMul: 1, jumpMul: 1, mistMul: 0.92, comboMul: 1, platformMul: 1.09, power: 'mist', rarity: 'rare'),
  SkinData(id: 'ginger', name: 'Ginger', shortName: 'GI', cost: 140, buff: '+Score', skill: 'Snack Rush', chargeRate: 1, scoreMul: 1.2, speedMul: 1.03, jumpMul: 1, mistMul: 1, comboMul: 1, platformMul: 1, power: 'score', rarity: 'rare'),
  SkinData(id: 'ninja', name: 'Ninja', shortName: 'NJ', cost: 220, buff: '+Speed', skill: 'Shadow Dash', chargeRate: 1.08, scoreMul: 1, speedMul: 1.16, jumpMul: 1.02, mistMul: 1, comboMul: 1, platformMul: 0.96, power: 'dash', rarity: 'rare'),
  SkinData(id: 'moon', name: 'Moon', shortName: 'MO', cost: 300, buff: 'Slow Mist', skill: 'Moon Bubble', chargeRate: 1, scoreMul: 1, speedMul: 0.97, jumpMul: 1, mistMul: 0.82, comboMul: 1.1, platformMul: 1, power: 'shield', rarity: 'epic'),
  SkinData(id: 'blossom', name: 'Blossom', shortName: 'BL', cost: 380, buff: '+Combo', skill: 'Petal Magnet', chargeRate: 1, scoreMul: 1.05, speedMul: 1, jumpMul: 1, mistMul: 1, comboMul: 1.55, platformMul: 1, power: 'magnet', rarity: 'epic'),
  SkinData(id: 'storm', name: 'Storm', shortName: 'ST', cost: 480, buff: '+Charge', skill: 'Thunder Pop', chargeRate: 1.35, scoreMul: 1, speedMul: 1, jumpMul: 1.02, mistMul: 1.02, comboMul: 1, platformMul: 1, power: 'clear', rarity: 'epic'),
  SkinData(id: 'moss', name: 'Moss', shortName: 'MS', cost: 560, buff: '+Landing', skill: 'Grow Perch', chargeRate: 0.95, scoreMul: 1, speedMul: 0.95, jumpMul: 1, mistMul: 0.96, comboMul: 1, platformMul: 1.18, power: 'platform', rarity: 'epic'),
  SkinData(id: 'royal', name: 'Royal', shortName: 'RY', cost: 720, buff: '+Royal', skill: 'Golden Combo', chargeRate: 0.92, scoreMul: 1.35, speedMul: 1, jumpMul: 1, mistMul: 1.05, comboMul: 1.2, platformMul: 1, power: 'combo', rarity: 'legend'),
  SkinData(id: 'fire', name: 'Fire', shortName: 'FI', cost: 820, buff: '+Jump', skill: 'Ember Wave', chargeRate: 1.05, scoreMul: 1.1, speedMul: 1.04, jumpMul: 1.09, mistMul: 1.08, comboMul: 1, platformMul: 0.96, power: 'fire', rarity: 'legend'),
  SkinData(id: 'zombie', name: 'Zombie', shortName: 'ZO', cost: 1000, buff: 'Free Revive', skill: 'Grave Bounce', chargeRate: 1, scoreMul: 1.05, speedMul: 0.98, jumpMul: 1.05, mistMul: 0.94, comboMul: 1, platformMul: 1.04, power: 'zombie', rarity: 'super'),
];

double clamp(num value, double min, double max) {
  return math.min(max, math.max(min, value.toDouble())).toDouble();
}

int clampInt(int value, int min, int max) {
  return math.min(max, math.max(min, value));
}

double lerp(double from, double to, double amount) {
  return from + (to - from) * amount;
}

double distance(double ax, double ay, double bx, double by) {
  return math.sqrt((ax - bx) * (ax - bx) + (ay - by) * (ay - by));
}
