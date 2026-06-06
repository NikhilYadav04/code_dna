import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum Rarity { common, uncommon, rare, epic, legendary, mythic }

extension RarityX on Rarity {
  String get label => switch (this) {
        Rarity.common => 'COMMON',
        Rarity.uncommon => 'UNCOMMON',
        Rarity.rare => 'RARE',
        Rarity.epic => 'EPIC',
        Rarity.legendary => 'LEGENDARY',
        Rarity.mythic => 'MYTHIC',
      };

  Color get color => switch (this) {
        Rarity.common => const Color(0xFF9E9E9E),
        Rarity.uncommon => AppColors.green,
        Rarity.rare => AppColors.cyan,
        Rarity.epic => AppColors.purple,
        Rarity.legendary => AppColors.orange,
        Rarity.mythic => AppColors.pink,
      };

  String get sigil => switch (this) {
        Rarity.common => '○',
        Rarity.uncommon => '◇',
        Rarity.rare => '◆',
        Rarity.epic => '✦',
        Rarity.legendary => '✧',
        Rarity.mythic => '⬢',
      };

  int get stars => switch (this) {
        Rarity.common => 1,
        Rarity.uncommon => 2,
        Rarity.rare => 3,
        Rarity.epic => 4,
        Rarity.legendary => 5,
        Rarity.mythic => 6,
      };
}

class Species {
  final String name;
  final String shortName;
  final String tagline;
  final String lore;
  final IconData icon;
  final List<String> traits;
  final Rarity rarity;

  const Species({
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.lore,
    required this.icon,
    required this.traits,
    required this.rarity,
  });
}
