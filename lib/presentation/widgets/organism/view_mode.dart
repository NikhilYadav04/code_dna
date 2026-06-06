import 'package:flutter/material.dart';

enum ViewMode { normal, xray, neural, cellular }

extension ViewModeX on ViewMode {
  String get label => switch (this) {
        ViewMode.normal => 'ORGANISM',
        ViewMode.xray => 'X-RAY',
        ViewMode.neural => 'NEURAL',
        ViewMode.cellular => 'CELLULAR',
      };

  String get shortLabel => switch (this) {
        ViewMode.normal => 'BIO',
        ViewMode.xray => 'XRY',
        ViewMode.neural => 'NRL',
        ViewMode.cellular => 'CEL',
      };

  IconData get icon => switch (this) {
        ViewMode.normal => Icons.accessibility_new,
        ViewMode.xray => Icons.medical_information_outlined,
        ViewMode.neural => Icons.psychology_outlined,
        ViewMode.cellular => Icons.biotech,
      };

  String get description => switch (this) {
        ViewMode.normal => 'FULL BIOME VIEW',
        ViewMode.xray => 'SKELETAL LANGUAGES',
        ViewMode.neural => 'NEURAL NETWORK',
        ViewMode.cellular => 'DNA HELIX CLOSE-UP',
      };
}
