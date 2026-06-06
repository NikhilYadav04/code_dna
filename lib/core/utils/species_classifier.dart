import 'package:flutter/material.dart';
import '../../data/models/dna_profile.dart';
import '../../data/models/species.dart';

class SpeciesClassifier {
  static Species classify(DnaProfile profile) {
    final rarity = _calculateRarity(profile);
    final type = _determineSpeciesType(profile);
    return _buildSpecies(type, rarity);
  }

  static Rarity _calculateRarity(DnaProfile profile) {
    final score = profile.totalStars +
        profile.user.followers * 5 +
        profile.user.publicRepos * 2 +
        profile.user.accountAgeYears * 10;

    if (score < 50) return Rarity.common;
    if (score < 250) return Rarity.uncommon;
    if (score < 1500) return Rarity.rare;
    if (score < 8000) return Rarity.epic;
    if (score < 50000) return Rarity.legendary;
    return Rarity.mythic;
  }

  static _SpeciesType _determineSpeciesType(DnaProfile profile) {
    final langs = profile.languageStats;
    if (langs.isEmpty) return _SpeciesType.wanderer;

    final dominantPct = langs.first.percentage;
    final dominant = langs.first.name;
    final variety = langs.length;

    // Polyglot — many languages with even distribution
    if (variety >= 5 && dominantPct < 0.4) {
      return _SpeciesType.polyglotPhoenix;
    }

    // Rust/C/C++ heavy → Kernel Hacker
    if (_isLowLevel(dominant)) return _SpeciesType.kernelHacker;

    // JS/TS heavy → Web Alchemist
    if (_isWebStack(dominant)) return _SpeciesType.webAlchemist;

    // Python heavy → Data Organism
    if (dominant == 'Python') return _SpeciesType.dataOrganism;

    // Mobile (Swift/Kotlin/Dart)
    if (_isMobile(dominant)) return _SpeciesType.mobileStrider;

    // Go/Shell heavy → DevOps Druid
    if (dominant == 'Go' || dominant == 'Shell') {
      return _SpeciesType.devopsDruid;
    }

    // Java/C# → Backend Behemoth
    if (dominant == 'Java' || dominant == 'C#') {
      return _SpeciesType.backendBehemoth;
    }

    // Ruby/PHP → Script Wizard
    if (dominant == 'Ruby' || dominant == 'PHP') {
      return _SpeciesType.scriptWizard;
    }

    // HTML/CSS dominant → Frontend Phoenix
    if (dominant == 'HTML' || dominant == 'CSS') {
      return _SpeciesType.frontendPhoenix;
    }

    return _SpeciesType.wanderer;
  }

  static bool _isLowLevel(String l) =>
      l == 'C' || l == 'C++' || l == 'Rust' || l == 'Assembly';

  static bool _isWebStack(String l) =>
      l == 'JavaScript' || l == 'TypeScript';

  static bool _isMobile(String l) =>
      l == 'Swift' || l == 'Kotlin' || l == 'Dart';

  static Species _buildSpecies(_SpeciesType type, Rarity rarity) {
    return switch (type) {
      _SpeciesType.kernelHacker => Species(
          name: 'KERNEL HACKER',
          shortName: 'KH-01',
          tagline: 'Speaks fluent silicon.',
          lore:
              'A rare breed that thrives at the lowest abstraction layer. Wields pointers like blades, treats memory as sacred ground. Often spotted near assembly listings at ungodly hours.',
          icon: Icons.memory,
          traits: const [
            'LOW-LEVEL DOMINANCE',
            'SYSTEM PROGRAMMING',
            'PERFORMANCE OBSESSED',
            'ZERO-COST ABSTRACTIONS',
          ],
          rarity: rarity,
        ),
      _SpeciesType.webAlchemist => Species(
          name: 'WEB ALCHEMIST',
          shortName: 'WA-02',
          tagline: 'Transmutes JavaScript into gold.',
          lore:
              'Master of the modern web. Bends frameworks to their will, conjures interactive experiences from raw markup. Their browser DevTools are always open. Always.',
          icon: Icons.web,
          traits: const [
            'JS/TS SPECIALIZATION',
            'FRAMEWORK FLUENCY',
            'COMPONENT ARCHITECT',
            'NPM MULTIVERSE',
          ],
          rarity: rarity,
        ),
      _SpeciesType.dataOrganism => Species(
          name: 'DATA ORGANISM',
          shortName: 'DO-03',
          tagline: 'Feeds on dataframes.',
          lore:
              'Lives in the realm of tensors and statistical distributions. Sees patterns where others see noise. Communicates with machines through Python and matplotlib.',
          icon: Icons.scatter_plot,
          traits: const [
            'PYTHON DOMINANT',
            'ML/DATA FOCUS',
            'NOTEBOOK NATIVE',
            'PATTERN HUNTER',
          ],
          rarity: rarity,
        ),
      _SpeciesType.mobileStrider => Species(
          name: 'MOBILE STRIDER',
          shortName: 'MS-04',
          tagline: 'Crafts pocket universes.',
          lore:
              'Builds worlds that fit in a palm. Battles platform fragmentation with grace. Speaks Swift, Kotlin, and Dart in a single breath.',
          icon: Icons.smartphone,
          traits: const [
            'CROSS-PLATFORM SAGE',
            'UI POLISH OBSESSED',
            'PIXEL PERFECTIONIST',
            'GESTURE WHISPERER',
          ],
          rarity: rarity,
        ),
      _SpeciesType.polyglotPhoenix => Species(
          name: 'POLYGLOT PHOENIX',
          shortName: 'PP-05',
          tagline: 'Dies in one language, reborn in five.',
          lore:
              'A legendary entity that refuses to be tied to one paradigm. Burns through technology stacks like wildfire, reborn stronger each time. The ultimate generalist.',
          icon: Icons.local_fire_department,
          traits: const [
            '5+ LANGUAGE FLUENCY',
            'PARADIGM AGNOSTIC',
            'INFINITE CURIOSITY',
            'TECH STACK NOMAD',
          ],
          rarity: rarity,
        ),
      _SpeciesType.devopsDruid => Species(
          name: 'DEVOPS DRUID',
          shortName: 'DD-06',
          tagline: 'Tames servers like wild beasts.',
          lore:
              'Walks among containers and orchestrators. Whispers to YAML. Their incantations summon entire infrastructures from thin air.',
          icon: Icons.cloud_outlined,
          traits: const [
            'GO/SHELL MASTERY',
            'INFRASTRUCTURE AS CODE',
            'PIPELINE PRIESTHOOD',
            'CONTAINER WHISPERER',
          ],
          rarity: rarity,
        ),
      _SpeciesType.backendBehemoth => Species(
          name: 'BACKEND BEHEMOTH',
          shortName: 'BB-07',
          tagline: 'Holds enterprises on its shoulders.',
          lore:
              'A creature of immense responsibility. Designs systems that handle millions. Speaks SQL fluently and dreams in microservices.',
          icon: Icons.dns,
          traits: const [
            'JAVA/C# DOMINANT',
            'DISTRIBUTED SYSTEMS',
            'SQL INCANTATIONS',
            'ENTERPRISE SCALE',
          ],
          rarity: rarity,
        ),
      _SpeciesType.scriptWizard => Species(
          name: 'SCRIPT WIZARD',
          shortName: 'SW-08',
          tagline: 'Automates the mundane.',
          lore:
              'A pragmatic spellcaster. Solves yesterday\'s problems with today\'s scripts. Their workflow is sacred, their dotfiles are art.',
          icon: Icons.auto_fix_high,
          traits: const [
            'RAPID PROTOTYPING',
            'AUTOMATION ARTISAN',
            'PRAGMATIC MAGIC',
            'GLUE CODE MASTER',
          ],
          rarity: rarity,
        ),
      _SpeciesType.frontendPhoenix => Species(
          name: 'FRONTEND PHOENIX',
          shortName: 'FP-09',
          tagline: 'Pixel by pixel, perfection.',
          lore:
              'Wields CSS like a brush. Lives at the intersection of design and code. Believes whitespace is everything.',
          icon: Icons.brush,
          traits: const [
            'CSS GRANDMASTER',
            'DESIGN SENSITIVITY',
            'BROWSER TAMER',
            'ANIMATION ARCHITECT',
          ],
          rarity: rarity,
        ),
      _SpeciesType.wanderer => Species(
          name: 'CODE WANDERER',
          shortName: 'CW-00',
          tagline: 'The journey is the code.',
          lore:
              'A free spirit unbound by single specialization. Walks many paths, masters none — yet adapts to all. The journey is just beginning.',
          icon: Icons.explore,
          traits: const [
            'EVOLVING IDENTITY',
            'DIVERSE INTERESTS',
            'OPEN PATH',
            'POTENTIAL INFINITE',
          ],
          rarity: rarity,
        ),
    };
  }
}

enum _SpeciesType {
  kernelHacker,
  webAlchemist,
  dataOrganism,
  mobileStrider,
  polyglotPhoenix,
  devopsDruid,
  backendBehemoth,
  scriptWizard,
  frontendPhoenix,
  wanderer,
}
