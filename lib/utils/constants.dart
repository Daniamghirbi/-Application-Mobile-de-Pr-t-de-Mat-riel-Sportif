import 'package:flutter/material.dart';

/// Couleurs de marque, identiques en mode clair et en mode sombre.
const kGreen = Color(0xFF16794B);
const kCanvas = Color(0xFFF5F7F4);
const kCanvasSombre = Color(0xFF101713);

/// Couleurs qui suivent le mode clair ou sombre du téléphone.
extension Palette on BuildContext {
  Color _choix(int clair, int sombre) =>
      Color(Theme.of(this).brightness == Brightness.dark ? sombre : clair);

  Color get ink => _choix(0xFF182820, 0xFFE4ECE6);
  Color get muted => _choix(0xFF647269, 0xFFA3B1A8);
  Color get accent => _choix(0xFF16794B, 0xFF74D3A0);
  Color get surface => _choix(0xFFFFFFFF, 0xFF1B2520);
  Color get champ => _choix(0xFFFAFBFA, 0xFF232E28);
  Color get bordure => _choix(0xFFE4EAE5, 0xFF33413A);
  Color get orange => _choix(0xFFA65A1C, 0xFFF0AE72);
  Color get rouge => _choix(0xFFB5473B, 0xFFF2998F);
  Color get teinteVerte => _choix(0xFFE6F3E8, 0xFF24402F);
  Color get teinteOrange => _choix(0xFFFFF1DF, 0xFF453420);
  Color get teinteBleue => _choix(0xFFE8EAFE, 0xFF2B3050);
}
